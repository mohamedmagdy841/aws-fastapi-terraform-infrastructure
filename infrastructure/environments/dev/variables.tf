variable "aws_region" {
  type = string
}

variable "aws_account_id" {
  description = "12-digit AWS account ID containing the deployment resources"
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "aws_account_id must contain exactly 12 digits."
  }
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

# Networking
variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks reserved for private subnets"
  type        = list(string)
}

variable "availability_zones" {
  description = "Availability zones for the subnets"
  type        = list(string)
}

variable "media_cors_allowed_origins" {
  description = "Browser origins allowed to use presigned S3 uploads"
  type        = list(string)
}

variable "db_name" {
  description = "Initial PostgreSQL database name"
  type        = string
  default     = "fastapi_app"
}

variable "db_username" {
  description = "RDS master username"
  type        = string
  default     = "fastapi_admin"
}

variable "db_instance_class" {
  description = "RDS instance class for dev/test"
  type        = string
  default     = "db.t4g.micro"
}

variable "ecr_repository_name" {
  description = "ECR repository name used by the application workflow"
  type        = string
  default     = "devops-web-app"
}

variable "github_oidc_subject" {
  description = "Exact immutable GitHub OIDC subject for the deployment repository and branch"
  type        = string
}

variable "app_parameter_path" {
  description = "SSM Parameter Store path prefix the EC2 role may read"
  type        = string
  default     = "/fastapi-app/"
}

variable "app_secret_name" {
  description = "Secrets Manager secret name the EC2 role may read"
  type        = string
  default     = "fastapi-app/secrets"
}

variable "app_runtime_environment" {
  description = "FastAPI APP_ENV value stored in Parameter Store"
  type        = string
  default     = "production"
}

variable "app_debug" {
  description = "FastAPI DEBUG setting stored in Parameter Store"
  type        = bool
  default     = false
}

variable "app_port" {
  description = "Container port stored in Parameter Store"
  type        = number
  default     = 8000

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535 && floor(var.app_port) == var.app_port
    error_message = "app_port must be an integer between 1 and 65535."
  }
}

variable "app_algorithm" {
  description = "JWT signing algorithm stored in Parameter Store"
  type        = string
  default     = "HS256"
}

variable "access_token_expire_minutes" {
  description = "Access token lifetime in minutes stored in Parameter Store"
  type        = number
  default     = 1440

  validation {
    condition     = var.access_token_expire_minutes > 0 && floor(var.access_token_expire_minutes) == var.access_token_expire_minutes
    error_message = "access_token_expire_minutes must be a positive integer."
  }
}

variable "alb_health_check_path" {
  description = "HTTP path the ALB uses to check application targets"
  type        = string
  default     = "/api/health"
}

variable "alb_path_patterns" {
  description = "Request path patterns routed to the FastAPI target group"
  type        = list(string)
  default     = ["/*"]
}

variable "alb_certificate_arn" {
  description = "Optional ACM certificate ARN in this region; when set, HTTP redirects to HTTPS"
  type        = string
  default     = null
  nullable    = true
}

variable "alb_deletion_protection" {
  description = "Whether deletion protection is enabled for the ALB"
  type        = bool
  default     = false
}

variable "app_ami_id" {
  description = "Pinned Ubuntu 26.04 amd64 AMI ID for application instances"
  type        = string

  validation {
    condition     = can(regex("^ami-[0-9a-f]+$", var.app_ami_id))
    error_message = "app_ami_id must be an AMI ID such as ami-0123456789abcdef0."
  }
}

variable "app_instance_type" {
  description = "EC2 instance type for the FastAPI Auto Scaling Group"
  type        = string
  default     = "t3.micro"
}

variable "app_root_volume_size" {
  description = "Encrypted gp3 root volume size in GiB"
  type        = number
  default     = 20

  validation {
    condition     = var.app_root_volume_size >= 8 && floor(var.app_root_volume_size) == var.app_root_volume_size
    error_message = "app_root_volume_size must be an integer of at least 8 GiB."
  }
}

variable "app_asg_min_size" {
  description = "Minimum number of FastAPI instances"
  type        = number
  default     = 1

  validation {
    condition     = var.app_asg_min_size >= 0 && floor(var.app_asg_min_size) == var.app_asg_min_size
    error_message = "app_asg_min_size must be a non-negative integer."
  }
}

variable "app_asg_desired_capacity" {
  description = "Desired number of FastAPI instances"
  type        = number
  default     = 1

  validation {
    condition     = var.app_asg_desired_capacity >= 0 && floor(var.app_asg_desired_capacity) == var.app_asg_desired_capacity
    error_message = "app_asg_desired_capacity must be a non-negative integer."
  }
}

variable "app_asg_max_size" {
  description = "Maximum number of FastAPI instances"
  type        = number
  default     = 1

  validation {
    condition     = var.app_asg_max_size >= 0 && floor(var.app_asg_max_size) == var.app_asg_max_size
    error_message = "app_asg_max_size must be a non-negative integer."
  }
}
