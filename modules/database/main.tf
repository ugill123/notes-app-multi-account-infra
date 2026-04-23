# =============================================================================
# RDS PostgreSQL Database Module
# =============================================================================

# 1. Generate a secure random password
resource "random_password" "db_password" {
  length           = 16
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# 2. Store the password in AWS Secrets Manager
resource "aws_secretsmanager_secret" "db_secret" {
  name                    = "${var.project_name}-${var.environment}-db-credentials"
  recovery_window_in_days = var.secret_recovery_window_in_days
  tags                    = { Name = "${var.project_name}-${var.environment}-db-secret" }
}

resource "aws_secretsmanager_secret_version" "db_secret_version" {
  secret_id = aws_secretsmanager_secret.db_secret.id
  secret_string = jsonencode({
    username = "dbadmin"
    password = random_password.db_password.result
    engine   = "postgres"
    port     = 5432
  })
}

# 3. Database Subnet Group
resource "aws_db_subnet_group" "this" {
  name       = "${var.project_name}-${var.environment}-db-subnet-group"
  subnet_ids = var.private_db_subnet_ids
  tags       = { Name = "${var.project_name}-${var.environment}-db-subnet-group" }
}

# 4. Database Security Group
# CIDR-based ingress is defined here as a baseline. The preferred SG-to-SG rule
# (ECS -> DB) is added at the environment level via aws_security_group_rule to
# avoid circular module dependencies.
resource "aws_security_group" "db_sg" {
  name        = "${var.project_name}-${var.environment}-db-sg"
  description = "Allow PostgreSQL traffic from the application layer"
  vpc_id      = var.vpc_id

  ingress {
    description = "PostgreSQL access from App Subnets (CIDR baseline)"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = var.private_app_subnet_cidrs
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-${var.environment}-db-sg" }
}

# 5. The RDS PostgreSQL Instance
resource "aws_db_instance" "this" {
  identifier     = "${var.project_name}-${var.environment}-db"
  engine         = "postgres"
  engine_version = var.engine_version

  # Compute & Storage Configuration
  instance_class    = var.db_instance_class
  allocated_storage = var.allocated_storage
  storage_type      = "gp3"

  # High Availability & Backups
  multi_az                 = var.multi_az
  backup_retention_period  = var.backup_retention_period
  delete_automated_backups = true

  # Credentials
  db_name  = "notesdb"
  username = "dbadmin"
  password = random_password.db_password.result

  # Network Placement
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  publicly_accessible    = false

  # Maintenance & Lifecycle
  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : var.final_snapshot_identifier
  apply_immediately         = true

  tags = { Name = "${var.project_name}-${var.environment}-db" }
}
