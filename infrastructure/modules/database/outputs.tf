output "endpoint" {
  description = "RDS endpoint including port"
  value       = aws_db_instance.this.endpoint
}

output "address" {
  description = "RDS hostname"
  value       = aws_db_instance.this.address
}

output "port" {
  description = "PostgreSQL port"
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Initial PostgreSQL database name"
  value       = aws_db_instance.this.db_name
}

output "master_user_secret_arn" {
  description = "Secrets Manager ARN for the RDS-managed master credentials"
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
