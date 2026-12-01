module "vpc" {
  source               = "../../modules/vpc"
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
  tags                 = local.common_tags
}

module "security_groups" {
  source       = "../../modules/security_groups"
  vpc_id       = module.vpc.vpc_id
  project_name = var.project_name
  environment  = var.environment
  tags         = local.common_tags
}

module "media" {
  source               = "../../modules/media"
  project_name         = var.project_name
  environment          = var.environment
  cors_allowed_origins = var.media_cors_allowed_origins
  tags                 = local.common_tags
}

module "database" {
  source                     = "../../modules/database"
  project_name               = var.project_name
  environment                = var.environment
  private_subnet_ids         = module.vpc.private_subnet_ids
  database_security_group_id = module.security_groups.database_security_group_id
  db_name                    = var.db_name
  db_username                = var.db_username
  instance_class             = var.db_instance_class
  tags                       = local.common_tags
}

module "ecr" {
  source          = "../../modules/ecr"
  repository_name = var.ecr_repository_name
  tags            = local.common_tags
}

module "deployment_iam" {
  source = "../../modules/deployment_iam"

  project_name        = var.project_name
  environment         = var.environment
  aws_region          = var.aws_region
  aws_account_id      = var.aws_account_id
  ecr_repository_arn  = module.ecr.repository_arn
  media_bucket_arn    = module.media.bucket_arn
  github_oidc_subject = var.github_oidc_subject
  parameter_path      = var.app_parameter_path
  secret_name         = var.app_secret_name
  tags                = local.common_tags
}
