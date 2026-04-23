variable "project_name" {
  description = "The name of the project for resource naming"
  type        = string
}

variable "environment" {
  description = "The environment name (e.g., shared, dev, staging, prod)"
  type        = string
}

variable "github_org" {
  description = "GitHub organization or username"
  type        = string
}

variable "github_repo" {
  description = "GitHub repository name (without org prefix)"
  type        = string
}

variable "role_type" {
  description = "The type of role to create: 'ecr_push' for shared account or 'ecs_deploy' for environment accounts"
  type        = string
  validation {
    condition     = contains(["ecr_push", "ecs_deploy"], var.role_type)
    error_message = "role_type must be either 'ecr_push' or 'ecs_deploy'."
  }
}

variable "ecr_repository_arn" {
  description = "The ARN of the ECR repository (required when role_type is 'ecr_push')"
  type        = string
  default     = ""
}

variable "ecs_execution_role_arn" {
  description = "The ARN of the ECS execution role (required when role_type is 'ecs_deploy')"
  type        = string
  default     = ""
}

variable "ecs_task_role_arn" {
  description = "The ARN of the ECS task role (required when role_type is 'ecs_deploy')"
  type        = string
  default     = ""
}
