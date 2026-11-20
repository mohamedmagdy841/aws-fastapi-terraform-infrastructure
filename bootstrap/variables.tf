variable "aws_region" {
  description = "AWS Region"
  type        = string
  default     = "eu-north-1"
}

variable "bucket_name" {
  description = "Terraform backend bucket"
  type        = string
}