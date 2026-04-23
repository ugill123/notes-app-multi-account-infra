# Shared account configuration - ECR Repository + GitHub OIDC
sso_profile       = "usman-personal-shared-account"
target_account_id = "099576492599"
project_name      = "notes-app"

# ECR Configuration
image_tag_mutability = "MUTABLE"
scan_on_push         = true
max_image_count      = 30
force_delete         = false

# Cross-account pull access for dev, staging, and prod
cross_account_arns = [
  "arn:aws:iam::723239944580:root",  # Dev account
  "arn:aws:iam::716911968999:root",  # Staging account
  "arn:aws:iam::288280712573:root"   # Prod account
]

# GitHub OIDC - Update these with your GitHub details
github_org  = "ugill123"
github_repo = "ecs-notes-app-cicd"
