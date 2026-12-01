output "vpc_id" {
  value = module.vpc.vpc_id
}

output "internet_gateway_id" {
  value = module.vpc.internet_gateway_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "media_bucket_name" {
  description = "Private S3 media bucket name"
  value       = module.media.bucket_name
}

output "media_bucket_arn" {
  description = "Private S3 media bucket ARN"
  value       = module.media.bucket_arn
}

output "cloudfront_distribution_id" {
  description = "Media CloudFront distribution ID"
  value       = module.media.cloudfront_distribution_id
}

output "cloudfront_domain_name" {
  description = "Media CloudFront distribution hostname"
  value       = module.media.cloudfront_domain_name
}

output "cdn_domain" {
  description = "CDN_DOMAIN value expected by the FastAPI app"
  value       = module.media.cdn_domain
}

output "alb_security_group_id" {
  description = "Security group ID for the application load balancer"
  value       = module.security_groups.alb_security_group_id
}

output "app_security_group_id" {
  description = "Security group ID for application instances"
  value       = module.security_groups.app_security_group_id
}

output "database_security_group_id" {
  description = "Security group ID for RDS"
  value       = module.security_groups.database_security_group_id
}

output "database_endpoint" {
  description = "RDS PostgreSQL endpoint including port"
  value       = module.database.endpoint
}

output "database_name" {
  description = "Initial PostgreSQL database name"
  value       = module.database.db_name
}

output "database_master_secret_arn" {
  description = "Secrets Manager ARN for the RDS-managed master credentials"
  value       = module.database.master_user_secret_arn
}

output "ecr_repository_name" {
  description = "ECR repository name used by GitHub Actions"
  value       = module.ecr.repository_name
}

output "ecr_repository_url" {
  description = "ECR repository URL for Docker image tags"
  value       = module.ecr.repository_url
}

output "ecr_repository_arn" {
  description = "ECR repository ARN for IAM policies"
  value       = module.ecr.repository_arn
}

output "ec2_instance_profile_name" {
  description = "Instance profile name to attach to application EC2 instances"
  value       = module.deployment_iam.ec2_instance_profile_name
}

output "github_actions_role_arn" {
  description = "Role ARN for GitHub Actions OIDC authentication"
  value       = module.deployment_iam.github_actions_role_arn
}

output "app_parameter_names" {
  description = "Names of the non-secret application parameters in Parameter Store"
  value       = module.app_config.parameter_names
}

output "app_secret_name" {
  description = "Secrets Manager container name for application secrets; its value is managed outside Terraform"
  value       = module.app_config.secret_name
}

output "app_secret_arn" {
  description = "Secrets Manager ARN for the application secret container"
  value       = module.app_config.secret_arn
}

output "alb_dns_name" {
  description = "Public DNS name of the application load balancer"
  value       = module.alb.dns_name
}

output "alb_url" {
  description = "Application load balancer URL; HTTPS when an ACM certificate is configured"
  value       = module.alb.url
}

output "alb_target_group_arn" {
  description = "Target group ARN for the application Auto Scaling Group"
  value       = module.alb.target_group_arn
}

output "app_asg_name" {
  description = "Auto Scaling Group name; set this as the GitHub Actions ASG_NAME variable"
  value       = module.app_compute.asg_name
}

output "app_launch_template_id" {
  description = "Launch template ID used by the application Auto Scaling Group"
  value       = module.app_compute.launch_template_id
}
