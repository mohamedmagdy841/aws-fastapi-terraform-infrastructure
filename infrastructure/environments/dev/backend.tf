terraform {
  backend "s3" {
    bucket       = "aws-devops-web-app-2026"
    key          = "dev/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}