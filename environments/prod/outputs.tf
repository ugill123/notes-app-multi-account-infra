# --- Networking Outputs ---
output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = module.networking.public_subnet_ids
}

output "private_app_subnet_ids" {
  description = "List of private app subnet IDs"
  value       = module.networking.private_app_subnet_ids
}

output "private_db_subnet_ids" {
  description = "List of private database subnet IDs"
  value       = module.networking.private_db_subnet_ids
}

output "private_app_subnet_cidrs" {
  description = "List of private app subnet CIDRs"
  value       = module.networking.private_app_subnet_cidrs
}

# --- Database Outputs ---
output "db_endpoint" {
  description = "The connection endpoint for the RDS database"
  value       = module.database.db_endpoint
  sensitive   = true
}

output "db_secret_arn" {
  description = "The ARN of the Secrets Manager secret containing DB credentials"
  value       = module.database.db_secret_arn
  sensitive   = true
}

output "db_security_group_id" {
  description = "The ID of the database security group"
  value       = module.database.db_security_group_id
}

# --- Load Balancer Outputs ---
output "alb_dns_name" {
  description = "The public DNS name of the load balancer"
  value       = module.load_balancer.alb_dns_name
}

output "alb_listener_arn" {
  description = "The ARN of the primary listener"
  value       = module.load_balancer.alb_listener_arn
}

output "alb_security_group_id" {
  description = "The ID of the ALB security group"
  value       = module.load_balancer.alb_security_group_id
}

# --- Compute Outputs ---
output "ecs_cluster_name" {
  description = "The name of the ECS cluster"
  value       = module.compute.ecs_cluster_name
}

output "ecs_service_name" {
  description = "The name of the ECS service"
  value       = module.compute.ecs_service_name
}

output "ecs_security_group_id" {
  description = "The ID of the ECS tasks security group"
  value       = module.compute.ecs_security_group_id
}

# --- GitHub OIDC Outputs ---
output "github_actions_ecs_deploy_role_arn" {
  description = "The ARN of the GitHub Actions ECS deploy role"
  value       = module.github_oidc.role_arn
}
