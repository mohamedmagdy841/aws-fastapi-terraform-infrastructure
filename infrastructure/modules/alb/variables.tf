variable "project_name" {
  description = "Project name used in resource names and tags"
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names and tags"
  type        = string
}

variable "vpc_id" {
  description = "VPC containing the application targets"
  type        = string
}

variable "public_subnet_ids" {
  description = "At least two public subnet IDs in distinct Availability Zones"
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "The public ALB requires at least two public subnets."
  }
}

variable "security_group_id" {
  description = "ALB security group allowing web ingress and app-port egress"
  type        = string
}

variable "app_port" {
  description = "HTTP port used by the application targets"
  type        = number

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535 && floor(var.app_port) == var.app_port
    error_message = "app_port must be an integer between 1 and 65535."
  }
}

variable "health_check_path" {
  description = "HTTP health check path exposed by the application"
  type        = string

  validation {
    condition     = startswith(var.health_check_path, "/")
    error_message = "health_check_path must start with '/'."
  }
}

variable "path_patterns" {
  description = "Request path patterns forwarded to the application target group"
  type        = list(string)

  validation {
    condition     = length(var.path_patterns) > 0 && length(var.path_patterns) <= 49
    error_message = "Provide between 1 and 49 path patterns."
  }
}

variable "certificate_arn" {
  description = "Optional ACM certificate ARN in the ALB's region; enables HTTPS and HTTP redirect"
  type        = string
  default     = null
  nullable    = true
}

variable "deletion_protection" {
  description = "Enable ALB deletion protection"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
}
