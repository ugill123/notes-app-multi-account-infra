# --- ECR Outputs ---
output "ecr_repository_url" {
  description = "The URL of the shared ECR repository"
  value       = module.ecr.repository_url
}

output "ecr_repository_arn" {
  description = "The ARN of the shared ECR repository"
  value       = module.ecr.repository_arn
}

output "ecr_repository_name" {
  description = "The name of the shared ECR repository"
  value       = module.ecr.repository_name
}

# --- GitHub OIDC Outputs ---
output "github_actions_ecr_push_role_arn" {
  description = "The ARN of the GitHub Actions ECR push role"
  value       = module.github_oidc.role_arn
}
