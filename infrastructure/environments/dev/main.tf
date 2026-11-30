module "vpc" {
  source               = "../../modules/vpc"
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
  tags                 = local.common_tags
}

module "media" {
  source               = "../../modules/media"
  project_name         = var.project_name
  environment          = var.environment
  cors_allowed_origins = var.media_cors_allowed_origins
  tags                 = local.common_tags
}
