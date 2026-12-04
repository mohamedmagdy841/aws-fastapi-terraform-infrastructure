# FastAPI AWS Infrastructure Setup

This guide provisions the AWS infrastructure and deploys the FastAPI app using Terraform, GitHub Actions OIDC, ECR, and SSM. EC2 instances run in public subnets behind the ALB; RDS runs in private subnets. SSH is not used.

**Application repository:** [aws-devops-web-app](https://github.com/mohamedmagdy841/aws-devops-web-app)

## 1. Prerequisites

- Terraform `>= 1.8`, AWS CLI, Git, and GitHub CLI (`gh`).
- AWS credentials for the target account with permission to create the listed infrastructure and IAM resources.
- Access to the FastAPI GitHub repository and permission to add repository variables.
- Choose the AWS region; the example configuration uses `eu-north-1`.

Confirm the AWS identity before continuing:

```bash
aws sts get-caller-identity
```

## 2. Create the Terraform state bucket

The infrastructure uses an S3 backend. The bucket must exist before `terraform init`.

```bash
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply \
  -var="aws_region=eu-north-1" \
  -var="bucket_name=aws-devops-web-app-2026"
```

If that bucket already exists, skip the apply. The bootstrap configuration enables versioning, encryption, and public-access blocking. Keep the bootstrap state file safe; it is local.

## 3. Set environment inputs

Copy the example file and edit the local, git-ignored tfvars file:

```bash
cp infrastructure/environments/dev/terraform.tfvars.example \
  infrastructure/environments/dev/terraform.tfvars
```

Set or verify these values:

| Input | What to set |
|---|---|
| `aws_region`, `aws_account_id` | Target AWS region and 12-digit account ID |
| `github_oidc_subject` | Exact immutable subject for the app repository's `main` branch |
| `app_ami_id` | Ubuntu 26.04 amd64 AMI ID for the selected region |
| `app_instance_type`, `app_asg_*` | EC2 size and minimum/desired/maximum capacity |
| `alb_certificate_arn` | Optional ACM certificate ARN in the same region; leave `null` for HTTP |
| `db_*`, `app_*` | Review database and application defaults for this environment |

Get the Ubuntu AMI ID (update the region if needed):

```bash
aws ssm get-parameter \
  --name /aws/service/canonical/ubuntu/server/26.04/stable/current/amd64/hvm/ebs-gp3/ami-id \
  --query Parameter.Value --output text --region eu-north-1
```

Get the immutable GitHub subject from the app repository:

```bash
gh auth status
gh api repos/OWNER/REPOSITORY \
  --jq '"repo:\(.owner.login)@\(.owner.id)/\(.name)@\(.id):ref:refs/heads/main"'
```

Put the output in `github_oidc_subject`. Never put secret values in tfvars.

## 4. Initialize and adopt existing IAM resources

```bash
terraform -chdir=infrastructure/environments/dev init
```

The GitHub OIDC provider was previously created in AWS. Import it before the first plan so Terraform adopts it:

```bash
terraform -chdir=infrastructure/environments/dev import \
  'module.deployment_iam.aws_iam_openid_connect_provider.github' \
  arn:aws:iam::266359798100:oidc-provider/token.actions.githubusercontent.com
```

Replace the account ID in that ARN if your target account differs. If the provider does not exist in the target account, skip the import and let Terraform create it.

The Parameter Store parameters and the application Secrets Manager container are created by the first infrastructure apply. If both are currently empty, that is expected: **skip the imports below**. Run them only for resources that already exist in this AWS account, or Terraform will report that the resource is not found.

The media bucket and CloudFront distribution are also created by that apply. You do not need to know `AWS_S3_BUCKET_NAME` or `CDN_DOMAIN` beforehand; Terraform passes their generated values directly into the SSM parameters. Read the output values after applying (Step 5).

```bash
for key in APP_ENV DEBUG PORT AWS_REGION AWS_S3_BUCKET_NAME CDN_DOMAIN ALGORITHM ACCESS_TOKEN_EXPIRE_MINUTES; do
  terraform -chdir=infrastructure/environments/dev import \
    "module.app_config.aws_ssm_parameter.app[\"${key}\"]" "/fastapi-app/${key}"
done

aws secretsmanager describe-secret --secret-id fastapi-app/secrets --query ARN --output text
terraform -chdir=infrastructure/environments/dev import \
  module.app_config.aws_secretsmanager_secret.app SECRET_ARN_FROM_PREVIOUS_COMMAND
```

## 5. Validate, review, and apply

```bash
terraform fmt -check -recursive infrastructure
terraform -chdir=infrastructure/environments/dev validate
terraform -chdir=infrastructure/environments/dev plan -out=tfplan
terraform -chdir=infrastructure/environments/dev show tfplan
```

Review the plan for replacements or deletions, especially for RDS, the media bucket, and existing imported resources. If it is expected:

```bash
terraform -chdir=infrastructure/environments/dev apply tfplan
```

The ASG starts one instance by default and Terraform does not wait for ALB health. The app image is deployed in Step 7.

After the first successful apply, get the generated media configuration with:

```bash
terraform -chdir=infrastructure/environments/dev output -raw media_bucket_name
terraform -chdir=infrastructure/environments/dev output -raw cdn_domain
```

`cdn_domain` includes the `https://` prefix expected by the app. The matching Parameter Store entries are `/fastapi-app/AWS_S3_BUCKET_NAME` and `/fastapi-app/CDN_DOMAIN`.

## 6. Add the application secret value

Terraform creates the Secrets Manager container but never manages its value. Create a protected JSON file outside the repository with these keys:

```json
{
  "DATABASE_URL": "postgresql+asyncpg://USER:PASSWORD@RDS_HOST:5432/fastapi_app",
  "SECRET_KEY": "GENERATE_A_LONG_RANDOM_VALUE"
}
```

Use the credentials in the RDS-managed secret to build `DATABASE_URL`. Then store the JSON as the first secret version:

```bash
chmod 600 /secure/path/fastapi-secrets.json
aws secretsmanager put-secret-value \
  --secret-id fastapi-app/secrets \
  --secret-string file:///secure/path/fastapi-secrets.json \
  --region eu-north-1
```

Do not commit the JSON file, put its values in tfvars, or pass them inline in shell history. The first app deployment will fail until this secret version exists.

## 7. Configure GitHub and deploy the app

In the FastAPI repository, set these under **Settings → Secrets and variables → Actions → Variables**:

| Variable | Value |
|---|---|
| `AWS_ROLE_ARN` | Terraform output `github_actions_role_arn` |
| `AWS_REGION` | Same region as Terraform, e.g. `eu-north-1` |
| `ECR_REPOSITORY` | Terraform output `ecr_repository_name` |
| `ASG_NAME` | Terraform output `app_asg_name` |

Get output values with:

```bash
terraform -chdir=infrastructure/environments/dev output
```

Push to the workflow's `main` branch (or run `workflow_dispatch`). GitHub Actions assumes the OIDC role, pushes the image to ECR, runs migrations and deploys to the in-service ASG instances through SSM.

## 8. Verify the working app

- In Systems Manager, confirm the EC2 instance is **Online**.
- In EC2 Auto Scaling, confirm the instance is **InService**.
- In EC2 Target Groups, confirm the target is **Healthy** after deployment.
- Open `terraform -chdir=infrastructure/environments/dev output -raw alb_url` and confirm the app loads.
- Check `/api/health`; the JSON status should be `ok` and the database should be connected.
- Test login and media upload/viewing to verify RDS, S3, and CloudFront integration.

The ALB uses HTTP unless `alb_certificate_arn` is configured. To use HTTPS, provide an ACM certificate for your domain in the same region and point the domain to the ALB.

## Main Terraform outputs

| Output | Use |
|---|---|
| `alb_url`, `alb_dns_name` | Open the application |
| `app_asg_name` | GitHub variable `ASG_NAME` |
| `github_actions_role_arn` | GitHub variable `AWS_ROLE_ARN` |
| `ecr_repository_name`, `ecr_repository_url` | GitHub image publishing |
| `database_endpoint`, `database_name` | Build `DATABASE_URL` |
| `media_bucket_name` | S3 bucket name used by the app |
| `cdn_domain` | CloudFront URL used by the app (`https://...`) |
| `app_secret_name` | Populate the application secret value |
| `app_parameter_names` | Review runtime Parameter Store names |
