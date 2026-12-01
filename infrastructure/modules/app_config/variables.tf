variable "project_name" {
  description = "Project name used in parameter descriptions and tags"
  type        = string
}

variable "environment" {
  description = "Environment name used in parameter descriptions and tags"
  type        = string
}

variable "aws_region" {
  description = "AWS region exposed to the application"
  type        = string
}

variable "parameter_path" {
  description = "Root path for application parameters, including leading and trailing slashes"
  type        = string

  validation {
    condition     = startswith(var.parameter_path, "/") && endswith(var.parameter_path, "/")
    error_message = "parameter_path must start and end with '/'."
  }
}

variable "secret_name" {
  description = "Secrets Manager container name for application secret values"
  type        = string
}

variable "app_runtime_environment" {
  description = "Value for the APP_ENV parameter"
  type        = string
}

variable "app_debug" {
  description = "Value for the DEBUG parameter"
  type        = bool
}

variable "app_port" {
  description = "Value for the PORT parameter"
  type        = number
}

variable "app_algorithm" {
  description = "Value for the ALGORITHM parameter"
  type        = string
}

variable "access_token_expire_minutes" {
  description = "Value for the ACCESS_TOKEN_EXPIRE_MINUTES parameter"
  type        = number
}

variable "s3_bucket_name" {
  description = "Application media bucket name"
  type        = string
}

variable "cdn_domain" {
  description = "Application CloudFront domain URL"
  type        = string
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
}
