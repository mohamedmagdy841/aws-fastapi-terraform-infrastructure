variable "project_name" {
  description = "Project name; must match the Project tag on application EC2 instances"
  type        = string
}

variable "environment" {
  description = "Environment name; must match the Environment tag on application EC2 instances"
  type        = string
}

variable "aws_region" {
  description = "AWS region containing the ECR repository, app parameters, and EC2 instances"
  type        = string
}

variable "aws_account_id" {
  description = "12-digit AWS account ID containing the deployment resources"
  type        = string
}

variable "ecr_repository_arn" {
  description = "ARN of the application ECR repository"
  type        = string
}

variable "media_bucket_arn" {
  description = "ARN of the private application media bucket"
  type        = string
}

variable "github_oidc_subject" {
  description = "Exact immutable GitHub OIDC sub claim, including the allowed branch"
  type        = string

  validation {
    condition     = startswith(var.github_oidc_subject, "repo:") && strcontains(var.github_oidc_subject, ":ref:refs/heads/") && !strcontains(var.github_oidc_subject, "*")
    error_message = "github_oidc_subject must be an exact immutable GitHub repository and branch subject with no wildcard."
  }
}

variable "parameter_path" {
  description = "SSM Parameter Store path prefix readable by the EC2 role, including leading and trailing slashes"
  type        = string

  validation {
    condition     = startswith(var.parameter_path, "/") && endswith(var.parameter_path, "/")
    error_message = "parameter_path must start and end with '/'."
  }
}

variable "secret_name" {
  description = "Secrets Manager secret name readable by the EC2 role"
  type        = string
}

variable "tags" {
  description = "Common resource tags; Project and Environment are used to scope SSM deployment targets"
  type        = map(string)
}
