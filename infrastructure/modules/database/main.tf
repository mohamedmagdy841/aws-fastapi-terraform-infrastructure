resource "aws_db_subnet_group" "this" {
  name        = "${var.project_name}-${var.environment}-db-subnets"
  description = "Private subnets for the ${var.environment} PostgreSQL database"
  subnet_ids  = var.private_subnet_ids

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-db-subnets"
  })
}

resource "aws_db_instance" "this" {
  identifier     = "${var.project_name}-${var.environment}-postgres"
  engine         = "postgres"
  instance_class = var.instance_class

  db_name  = var.db_name
  username = var.db_username
  port     = 5432

  manage_master_user_password = true

  allocated_storage       = 20
  storage_type            = "gp3"
  storage_encrypted       = true
  multi_az                = false
  publicly_accessible     = false
  backup_retention_period = 0
  deletion_protection     = false
  skip_final_snapshot     = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.database_security_group_id]

  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-postgres"
  })
}
