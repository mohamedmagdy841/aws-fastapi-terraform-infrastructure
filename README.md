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

### 5. IAM, OIDC, SSM, and private-subnet connectivity

Create Terraform resources for:

- An EC2 instance role/profile for SSM management, ECR pulls, S3 access, and reading required app configuration/secrets.
- A GitHub OIDC provider and repository/branch-scoped role with ECR push and SSM command permissions.
- NAT or required VPC endpoints so private instances can reach ECR, SSM, S3, Secrets Manager, and Parameter Store.

Keep inbound SSH closed.

**Check:** A test EC2 instance can register Online in Systems Manager and authenticate to ECR.

### 6. Secrets Manager and Parameter Store

Create the secret and parameter resources/paths. Put `DATABASE_URL` and `SECRET_KEY` in Secrets Manager; put non-secret settings (app environment, region, S3 bucket, and CDN domain) in Parameter Store. Use outputs from Steps 1 and 2; limit EC2 access to the required paths.

**Check:** The EC2 role can retrieve the settings. Protect Terraform state: `sensitive` hides values in normal CLI output but does not remove them from state. Prefer creating secret containers in Terraform and injecting secret values through a protected process.

### 7. ALB and target group

Create an ALB security group allowing web traffic from users and an app security group allowing the app port only from the ALB security group. Create the public ALB, target group, listener, and app health check.

**Check:** Terraform outputs the ALB DNS name and the listener forwards to the target group. It is expected to have no healthy targets yet.

### 7. Launch template

Create a launch template for private instances with the app security group, EC2 instance profile, instance image/size, and startup configuration for Docker, SSM Agent, and deployment prerequisites.

**Check:** A test instance launches privately, registers Online in SSM, and reaches the required AWS services.

### 8. Auto Scaling Group

Create the ASG in private subnets using the launch template. Attach it to the target group from Step 6 and set minimum, desired, and maximum capacity.

**Check:** Instances register with the target group. They become Healthy after deployment in Step 9 and pass the health check.

### 9. GitHub Actions deployment

The workflow YAML belongs in the FastAPI app repository. Configure it to assume the OIDC role, build and push a commit-tagged image to ECR, then deploy through SSM Run Command. On the instance, retrieve configuration/secrets, run migrations, and restart the app.

Configure required GitHub repository variables (role ARN, AWS region, ECR repository). Manage them with the GitHub Terraform provider or GitHub repository settings. Do not use long-lived AWS keys or SSH keys.

**Check:** A push completes OIDC authentication, ECR push, and SSM deployment; the ALB target becomes Healthy; the app can use RDS and S3/CloudFront.

## What to do now

Start with **Step 1: security groups**. Then provision media, database, and ECR before creating the ALB and app compute.
