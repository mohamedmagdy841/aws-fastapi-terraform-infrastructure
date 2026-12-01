locals {
  parameters = {
    APP_ENV                     = var.app_runtime_environment
    DEBUG                       = tostring(var.app_debug)
    PORT                        = tostring(var.app_port)
    AWS_REGION                  = var.aws_region
    AWS_S3_BUCKET_NAME          = var.s3_bucket_name
    CDN_DOMAIN                  = var.cdn_domain
    ALGORITHM                   = var.app_algorithm
    ACCESS_TOKEN_EXPIRE_MINUTES = tostring(var.access_token_expire_minutes)
  }

  parameter_root = trimsuffix(var.parameter_path, "/")
}

resource "aws_ssm_parameter" "app" {
  for_each = local.parameters

  name        = "${local.parameter_root}/${each.key}"
  description = "${each.key} configuration for ${var.project_name} ${var.environment}"
  type        = "String"
  tier        = "Standard"
  value       = each.value

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-${lower(each.key)}"
  })
}

# Terraform owns the secret metadata only. Secret versions and values must be
# provisioned separately so credentials never enter Terraform state.
resource "aws_secretsmanager_secret" "app" {
  name                    = var.secret_name
  description             = "Sensitive runtime configuration for ${var.project_name} ${var.environment}"
  recovery_window_in_days = 7
  tags                    = var.tags
}
