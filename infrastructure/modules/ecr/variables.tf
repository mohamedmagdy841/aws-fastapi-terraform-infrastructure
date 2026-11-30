variable "repository_name" {
  description = "ECR repository name used by the FastAPI GitHub Actions workflow"
  type        = string
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
}
