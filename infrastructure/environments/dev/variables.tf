variable "aws_region" {
  type = string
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
