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
  app_port     = var.app_port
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

module "app_config" {
  source = "../../modules/app_config"

  project_name                = var.project_name
  environment                 = var.environment
  aws_region                  = var.aws_region
  parameter_path              = var.app_parameter_path
  secret_name                 = var.app_secret_name
  app_runtime_environment     = var.app_runtime_environment
  app_debug                   = var.app_debug
  app_port                    = var.app_port
  app_algorithm               = var.app_algorithm
  access_token_expire_minutes = var.access_token_expire_minutes
  s3_bucket_name              = module.media.bucket_name
  cdn_domain                  = module.media.cdn_domain
  tags                        = local.common_tags
}

module "alb" {
  source = "../../modules/alb"

  project_name        = var.project_name
  environment         = var.environment
  vpc_id              = module.vpc.vpc_id
  public_subnet_ids   = module.vpc.public_subnet_ids
  security_group_id   = module.security_groups.alb_security_group_id
  app_port            = var.app_port
  health_check_path   = var.alb_health_check_path
  path_patterns       = var.alb_path_patterns
  certificate_arn     = var.alb_certificate_arn
  deletion_protection = var.alb_deletion_protection
  tags                = local.common_tags
}

module "app_compute" {
  source = "../../modules/app_compute"

  project_name          = var.project_name
  environment           = var.environment
  ami_id                = var.app_ami_id
  instance_type         = var.app_instance_type
  root_volume_size      = var.app_root_volume_size
  min_size              = var.app_asg_min_size
  desired_capacity      = var.app_asg_desired_capacity
  max_size              = var.app_asg_max_size
  public_subnet_ids     = module.vpc.public_subnet_ids
  app_security_group_id = module.security_groups.app_security_group_id
  instance_profile_name = module.deployment_iam.ec2_instance_profile_name
  target_group_arn      = module.alb.target_group_arn
  tags                  = local.common_tags
}
