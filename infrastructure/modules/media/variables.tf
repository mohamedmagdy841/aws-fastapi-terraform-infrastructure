variable "project_name" {
  description = "Project name used in resource names"
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names"
  type        = string
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
}

variable "cors_allowed_origins" {
  description = "Browser origins allowed to use presigned S3 uploads"
  type        = list(string)
}

