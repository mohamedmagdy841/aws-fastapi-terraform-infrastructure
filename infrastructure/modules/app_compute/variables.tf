variable "project_name" {
  description = "Project name used in resource names and instance tags"
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names and instance tags"
  type        = string
}

variable "ami_id" {
  description = "Pinned Ubuntu 26.04 amd64 AMI ID"
  type        = string

  validation {
    condition     = can(regex("^ami-[0-9a-f]+$", var.ami_id))
    error_message = "ami_id must be a valid AMI ID."
  }
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "root_volume_size" {
  description = "Encrypted gp3 root volume size in GiB"
  type        = number

  validation {
    condition     = var.root_volume_size >= 8 && floor(var.root_volume_size) == var.root_volume_size
    error_message = "root_volume_size must be an integer of at least 8 GiB."
  }
}

variable "min_size" {
  description = "Minimum Auto Scaling Group capacity"
  type        = number
}

variable "desired_capacity" {
  description = "Desired Auto Scaling Group capacity"
  type        = number
}

variable "max_size" {
  description = "Maximum Auto Scaling Group capacity"
  type        = number
}

variable "public_subnet_ids" {
  description = "Public subnets for the current public-instance deployment design"
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "The application ASG requires at least two public subnets."
  }
}

variable "app_security_group_id" {
  description = "Application security group; inbound traffic should be limited to the ALB security group"
  type        = string
}

variable "instance_profile_name" {
  description = "EC2 instance profile with SSM, ECR pull, S3, Parameter Store, and Secrets Manager permissions"
  type        = string
}

variable "target_group_arn" {
  description = "ALB target group ARN for application instances"
  type        = string
}

variable "tags" {
  description = "Common tags; Project and Environment are also propagated to instances for SSM scoping"
  type        = map(string)
}
