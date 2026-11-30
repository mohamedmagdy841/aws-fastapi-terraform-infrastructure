variable "vpc_id" {
  description = "VPC where the application security groups are created"
  type        = string
}

variable "project_name" {
  description = "Project name used in resource names"
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names"
  type        = string
}

variable "app_port" {
  description = "Application listener port"
  type        = number
  default     = 8000
}

variable "database_port" {
  description = "PostgreSQL listener port"
  type        = number
  default     = 5432
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
}
