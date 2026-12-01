# FastAPI AWS Infrastructure Rollout

This is a Terraform deployment guide. Declare AWS resources in Terraform modules/resources and connect them from `infrastructure/environments/dev`; do not create them manually in the AWS console.

The VPC is already applied. For each step, update Terraform, run `fmt` and `validate`, inspect `plan`, then `apply`. Move on when its check passes.

## Suggested module layout

Create a module for a cohesive infrastructure capability, not automatically for every AWS resource or every service. Keep `environments/dev/main.tf` as the composition layer that passes IDs and variables between modules.

| Capability | Suggested module | Group these resources |
|---|---|---|
| Existing network | `modules/vpc` | VPC, subnets, IGW, route tables; keep its name and state address |
| Security boundaries | `modules/security_groups` | ALB, app, and database security groups |
| Media | `modules/media` | Private S3 bucket and its CloudFront distribution/OAC |
| Database | `modules/database` | DB subnet group, RDS PostgreSQL, parameter group if needed |
| Container registry | `modules/ecr` | ECR repository and lifecycle policy |
| Deployment identity | `modules/deployment_iam` | EC2 instance role/profile, GitHub OIDC provider/role, scoped policies |
| App configuration | `modules/app_config` | Parameter Store paths and Secrets Manager secret containers; avoid managing secret values in Terraform state |
| Traffic entry | `modules/alb` | ALB, listener, target group, listener rules |
| App capacity | `modules/app_compute` | Launch template and ASG, which are usually changed and reviewed together |

A module should have a clear purpose, typed inputs, useful outputs, and no hidden dependencies on a particular environment. Avoid tiny wrappers around one resource unless they add reuse or a clear boundary. Avoid one giant module for the whole application. Keep workflow YAML in the app repository; it is not an AWS infrastructure module.

## Provisioning order

### 0. VPC — complete

The applied VPC should provide two public and two private subnets across Availability Zones, an Internet Gateway, and public/private route tables.

**Check:** Terraform outputs include the VPC ID and public/private subnet IDs.

### 1. Security groups

Create `modules/security_groups` for the ALB, app, and database security groups. This lets RDS and ALB rules refer to stable security-group IDs without putting those rules inside unrelated service modules.

**Check:** Outputs expose the security-group IDs; app ingress is limited to the ALB group, and database ingress to the app group.

### 2. S3 and CloudFront

Create a private media bucket with public access blocked and a CloudFront distribution using Origin Access Control (OAC). Export the bucket name and CDN domain.

**Check:** CloudFront can retrieve an object while direct public bucket access is blocked.

### 3. RDS PostgreSQL

Create a DB subnet group across the private subnets and a private RDS instance. Allow PostgreSQL traffic only from the app security group. Export the endpoint and database name.

**Check:** RDS is not publicly accessible and app-network connectivity succeeds.

### 4. ECR repository

Create the app image repository and export its URI. The image will be pushed by GitHub Actions in Step 9; a manual push is not required.

**Check:** The repository exists and its URI is available from Terraform outputs.

### 5. IAM, OIDC, and SSM

Create Terraform resources for:

- An EC2 instance role/profile for SSM management, ECR pulls, S3 access, and reading required app configuration/secrets.
- A GitHub OIDC provider and repository/branch-scoped role with ECR push and SSM command permissions.

The current deployment design places EC2 in a public subnet and RDS in private subnets. The EC2 instance needs a public IPv4 address, a public-subnet route to the Internet Gateway, and outbound HTTPS to reach ECR, SSM, S3, Secrets Manager, and Parameter Store. This does not require NAT or VPC endpoints. Keep inbound SSH closed and do not expose the app instance directly to general inbound traffic; use the intended load balancer security-group path.

If EC2 moves to private subnets later, add NAT or the required VPC endpoints before expecting it to reach those services.

The existing GitHub OIDC provider was created manually. Before the first plan, import it into this module's Terraform state so Terraform adopts it instead of attempting to create a duplicate:

```bash
terraform -chdir=infrastructure/environments/dev import \
  'module.deployment_iam.aws_iam_openid_connect_provider.github' \
  arn:aws:iam::266359798100:oidc-provider/token.actions.githubusercontent.com
```

Set `github_oidc_subject` in `terraform.tfvars` to the exact immutable subject produced by the `gh api` command in the app repository's `docs/ec2-deployment-options.md`. The example file includes a placeholder to replace.

**Check:** Terraform outputs include the EC2 instance profile name and GitHub role ARN. A test EC2 instance can register Online in Systems Manager and authenticate to ECR.

### 6. Secrets Manager and Parameter Store

`modules/app_config` creates the `/fastapi-app/` String parameters used by the app (`APP_ENV`, `DEBUG`, `PORT`, `AWS_REGION`, `AWS_S3_BUCKET_NAME`, `CDN_DOMAIN`, `ALGORITHM`, and `ACCESS_TOKEN_EXPIRE_MINUTES`) and the `fastapi-app/secrets` Secrets Manager container. Values for the parameters come from Terraform variables and the media module outputs.

Terraform manages only the secret container metadata. It does not manage a secret version or value, so `DATABASE_URL` and `SECRET_KEY` do not enter Terraform state. After apply, populate the JSON secret value through a secure process outside Terraform, such as `aws secretsmanager put-secret-value` with a protected local JSON file. Do not commit that file or put its contents in `terraform.tfvars`. The app cannot retrieve the secret until its first value is added.

The RDS module separately creates an RDS-managed master credential secret. This app secret container is for the application runtime values described in the FastAPI README.

If these parameter names or the secret container already exist from the earlier manual deployment, import the existing objects before the first plan instead of creating duplicates. Import each parameter using address `module.app_config.aws_ssm_parameter.app["<KEY>"]` and ID `/fastapi-app/<KEY>`; import the secret container using address `module.app_config.aws_secretsmanager_secret.app` and its existing ARN. Importing the secret container does not add its value to Terraform management.

**Check:** The EC2 role can retrieve the parameter path and app secret after the secret value is populated. Terraform outputs expose only parameter names and the secret container name/ARN.

### 7. ALB and target group

Create an ALB security group allowing web traffic from users and an app security group allowing the app port only from the ALB security group. Create the public ALB, target group, listener, and app health check.

**Check:** Terraform outputs the ALB DNS name and the listener forwards to the target group. It is expected to have no healthy targets yet.

### 8. Launch template

`modules/app_compute` creates a launch template using the pinned Ubuntu 26.04 amd64 AMI, instance profile, app security group, encrypted gp3 root volume, IMDSv2, and user data that installs AWS CLI, Docker, and SSM Agent. For the current public-subnet design, instances receive public IPv4 addresses; the app security group still accepts app traffic only from the ALB and has no SSH ingress.

**Input:** Set `app_ami_id` to an Ubuntu 26.04 amd64 AMI ID for `aws_region`. Set `app_instance_type` and `app_root_volume_size` as needed.

For `eu-north-1`, retrieve the current Ubuntu 26.04 amd64 gp3 AMI ID with:

```bash
aws ssm get-parameter \
  --name /aws/service/canonical/ubuntu/server/26.04/stable/current/amd64/hvm/ebs-gp3/ami-id \
  --query Parameter.Value \
  --output text \
  --region eu-north-1
```

**Check:** An instance launches in a public subnet, registers Online in SSM, and reaches the required AWS services.

### 9. Auto Scaling Group

The module also creates the ASG across the public subnets, attaches it to the Step 7 target group, enables ELB health checks, and propagates the `Project` and `Environment` tags required by the GitHub OIDC role's SSM restrictions. Defaults are one instance for minimum, desired, and maximum capacity. The ASG name is output as `app_asg_name`; set that output as the GitHub repository variable `ASG_NAME` for the deployment workflow.

Terraform does not wait for target health during creation because the app image is deployed later by GitHub Actions. Targets should become Healthy after the first successful deployment.

### 10. GitHub Actions deployment

The workflow YAML belongs in the FastAPI app repository. Configure it to assume the OIDC role, build and push a commit-tagged image to ECR, then deploy through SSM Run Command. On the instance, retrieve configuration/secrets, run migrations, and restart the app.

Configure required GitHub repository variables (`AWS_ROLE_ARN`, `AWS_REGION`, `ECR_REPOSITORY`, and `ASG_NAME`). Manage them with the GitHub Terraform provider or GitHub repository settings. Do not use long-lived AWS keys or SSH keys.

**Check:** A push completes OIDC authentication, ECR push, and SSM deployment; the ALB target becomes Healthy; the app can use RDS and S3/CloudFront.

## What to do now

The VPC, security groups, media bucket/CloudFront, database, ECR, deployment IAM, app configuration, ALB, and app compute modules are implemented. Before the first plan, replace `app_ami_id` in `terraform.tfvars` with an Ubuntu 26.04 amd64 AMI ID for the selected region.
