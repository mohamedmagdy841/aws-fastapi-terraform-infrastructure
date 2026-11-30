variable "project_name" {
  description = "Project name used in resource names"
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs spanning at least two Availability Zones for the DB subnet group"
  type        = list(string)
}

variable "database_security_group_id" {
  description = "Security group that permits PostgreSQL only from the app security group"
  type        = string
}

variable "db_name" {
  description = "Initial PostgreSQL database name"
  type        = string
}

variable "db_username" {
  description = "Master database username"
  type        = string
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t4g.micro"
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
}
