# ECR Module

Creates an Elastic Container Registry repository with lifecycle policies and optional cross-account access.

## Resources Created

- ECR Repository (AES256 encrypted, scan-on-push)
- Lifecycle policy (retains last N images)
- Cross-account pull policy (optional)

## Cross-Account Access

When `cross_account_arns` is provided, a repository policy is created that allows the specified AWS accounts to pull images. This is used for the shared ECR pattern where images are pushed to a central account and pulled by dev/staging/prod accounts.

## Usage

```hcl
module "ecr" {
  source = "../../modules/ecr"

  project_name       = "notes-app"
  environment        = "shared"
  scan_on_push       = true
  max_image_count    = 30

  cross_account_arns = [
    "arn:aws:iam::723239944580:root",   # Dev
    "arn:aws:iam::716911968999:root",   # Staging
    "arn:aws:iam::288280712573:root"    # Prod
  ]
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| project_name | Project name | string | — |
| environment | Environment name | string | — |
| image_tag_mutability | MUTABLE or IMMUTABLE | string | "MUTABLE" |
| scan_on_push | Scan images on push | bool | true |
| max_image_count | Max images to retain | number | 30 |
| cross_account_arns | Account ARNs for pull access | list(string) | [] |
| force_delete | Delete repo even with images | bool | false |

## Outputs

| Name | Description |
|------|-------------|
| repository_url | ECR repository URL |
| repository_arn | ECR repository ARN |
| repository_name | ECR repository name |
