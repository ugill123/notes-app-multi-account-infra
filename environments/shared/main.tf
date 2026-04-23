# =============================================================================
# Shared Account - ECR Repository + GitHub OIDC
# =============================================================================

# --- ECR Repository ---
module "ecr" {
  source = "../../modules/ecr"

  project_name         = var.project_name
  environment          = "shared"
  image_tag_mutability = var.image_tag_mutability
  scan_on_push         = var.scan_on_push
  max_image_count      = var.max_image_count
  force_delete         = var.force_delete
  cross_account_arns   = var.cross_account_arns
}

# --- GitHub OIDC (ECR Push Role) ---
module "github_oidc" {
  source = "../../modules/github_oidc"

  project_name       = var.project_name
  environment        = "shared"
  github_org         = var.github_org
  github_repo        = var.github_repo
  role_type          = "ecr_push"
  ecr_repository_arn = module.ecr.repository_arn
}
