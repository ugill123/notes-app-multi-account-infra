output "db_endpoint" {
  description = "The connection endpoint for the RDS database"
  value       = aws_db_instance.this.endpoint
}

output "db_secret_arn" {
  description = "The ARN of the Secrets Manager secret containing DB credentials"
  value       = aws_secretsmanager_secret.db_secret.arn
}

output "db_security_group_id" {
  description = "The ID of the database security group"
  value       = aws_security_group.db_sg.id
}