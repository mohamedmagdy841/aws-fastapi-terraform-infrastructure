output "parameter_names" {
  description = "Parameter Store names keyed by application setting"
  value       = { for key, parameter in aws_ssm_parameter.app : key => parameter.name }
}

output "secret_name" {
  description = "Secrets Manager container name; no secret value is managed by this module"
  value       = aws_secretsmanager_secret.app.name
}

output "secret_arn" {
  description = "Secrets Manager container ARN"
  value       = aws_secretsmanager_secret.app.arn
}
