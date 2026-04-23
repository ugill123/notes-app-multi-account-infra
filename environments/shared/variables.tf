variable "aws_region" {
  description = "The AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "sso_profile" {
  description = "The AWS SSO profile name configured on your local machine"
  type        = string
}

variable "target_account_id" {
  description = "The 12-digit AWS Account ID for the shared account"
  type        = string
}

variable "deploy_role_name" {
  description = "The IAM role name to assume in the target account"
  type        = string
  default     = "Terraform-Deploy-Role"
}

variable "project_name" {
  description = "The base name of the project"
  type        = string
}

# --- ECR Variables ---

variable "image_tag_mutability" {
  description = "The tag mutability setting for the ECR repository (MUTABLE or IMMUTABLE)"
  type        = string
  default     = "MUTABLE"
}

variable "scan_on_push" {
  description = "Whether images are scanned for vulnerabilities on push"
  type        = bool
  default     = true
}

variable "max_image_count" {
  description = "Maximum number of images to retain in the repository"
  type        = number
  default     = 30
}

variable "force_delete" {
  description = "Whether to delete the repository even if it contains images"
  type        = bool
  default     = false
}

variable "cross_account_arns" {
  description = "List of AWS account root ARNs allowed to pull images (dev, staging, prod accounts)"
  type        = list(string)
  default     = []
}

# --- GitHub OIDC Variables ---

variable "github_org" {
  description = "GitHub organization or username that owns the app repository"
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name for the application code (without org prefix)"
  type        = string
}
