# GitHub OIDC Module

Creates a GitHub Actions OIDC identity provider and IAM role for keyless authentication from GitHub Actions to AWS. No access keys are stored anywhere.

## Resources Created

- GitHub OIDC Identity Provider
- IAM Role with OIDC trust policy (scoped to a specific GitHub repo)
- ECR push policy (when `role_type = "ecr_push"`) or ECS deploy policy (when `role_type = "ecs_deploy"`)

## Role Types

| Type | Account | Role Name | Purpose |
|------|---------|-----------|---------|
| `ecr_push` | Shared | `GitHub-Actions-ECR-Push-Role` | Push container images to ECR |
| `ecs_deploy` | Dev/Staging/Prod | `GitHub-Actions-ECS-Deploy-Role` | Deploy new task definitions to ECS |

## Usage — Shared Account (ECR Push)

```hcl
module "github_oidc" {
  source = "../../modules/github_oidc"

  project_name       = "notes-app"
  environment        = "shared"
  github_org         = "your-org"
  github_repo        = "notes-app"
  role_type          = "ecr_push"
  ecr_repository_arn = module.ecr.repository_arn
}
```

## Usage — Environment Account (ECS Deploy)

```hcl
module "github_oidc" {
  source = "../../modules/github_oidc"

  project_name           = "notes-app"
  environment            = "dev"
  github_org             = "your-org"
  github_repo            = "notes-app"
  role_type              = "ecs_deploy"
  ecs_execution_role_arn = module.compute.ecs_execution_role_arn
  ecs_task_role_arn      = module.compute.ecs_task_role_arn
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| project_name | Project name | string | — |
| environment | Environment name | string | — |
| github_org | GitHub org or username | string | — |
| github_repo | GitHub repo name | string | — |
| role_type | `ecr_push` or `ecs_deploy` | string | — |
| ecr_repository_arn | ECR repo ARN (for ecr_push) | string | "" |
| ecs_execution_role_arn | ECS execution role ARN (for ecs_deploy) | string | "" |
| ecs_task_role_arn | ECS task role ARN (for ecs_deploy) | string | "" |

## Outputs

| Name | Description |
|------|-------------|
| role_arn | The ARN of the GitHub Actions IAM role |
| role_name | The name of the IAM role |
| oidc_provider_arn | The ARN of the OIDC provider |
