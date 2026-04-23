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
  description = "The 12-digit AWS Account ID for this environment"
  type        = string
}

variable "deploy_role_name" {
  description = "The IAM role name to assume in the target account"
  type        = string
  default     = "Terraform-Deploy-Role"
}

variable "environment" {
  description = "The environment name (dev, staging, prod)"
  type        = string
}

variable "project_name" {
  description = "The base name of the project"
  type        = string
}

# --- Networking Variables ---

variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string
}

variable "azs" {
  description = "List of Availability Zones to deploy resources into"
  type        = list(string)
}

variable "public_subnets" {
  description = "List of public subnet CIDR blocks for the Application Load Balancer and NAT Gateway"
  type        = list(string)
}

variable "private_app_subnets" {
  description = "List of private app subnet CIDR blocks for ECS Fargate containers"
  type        = list(string)
}

variable "private_db_subnets" {
  description = "List of private database subnet CIDR blocks for the completely isolated RDS instance"
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "Set to true to provision a single shared NAT Gateway to save costs, or false for HA (one per AZ)"
  type        = bool
}

variable "enable_vpc_flow_logs" {
  description = "Whether to enable VPC Flow Logs to CloudWatch"
  type        = bool
  default     = true
}

variable "flow_log_retention_in_days" {
  description = "Number of days to retain VPC Flow Logs"
  type        = number
  default     = 30
}

# --- Database Variables ---

variable "db_instance_class" {
  description = "The compute and memory capacity of the Amazon RDS instance"
  type        = string
}

variable "multi_az" {
  description = "Specifies if the RDS instance is multi-AZ for High Availability"
  type        = bool
}

variable "allocated_storage" {
  description = "The allocated storage in gigabytes"
  type        = number
}

variable "backup_retention_period" {
  description = "How many days to keep automated backups"
  type        = number
}

variable "deletion_protection" {
  description = "If true, the database cannot be deleted"
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "If true, no final snapshot is created when the database is deleted"
  type        = bool
  default     = false
}

variable "final_snapshot_identifier" {
  description = "The name of the final snapshot when the database is deleted"
  type        = string
  default     = null
}

variable "secret_recovery_window_in_days" {
  description = "Number of days Secrets Manager waits before permanently deleting a secret"
  type        = number
  default     = 30
}

# --- Load Balancer Variables ---

variable "enable_https" {
  description = "Whether to enable HTTPS listener with ACM certificate"
  type        = bool
  default     = false
}

variable "certificate_arn" {
  description = "The ARN of the ACM certificate for HTTPS"
  type        = string
  default     = ""
}

# --- Compute Variables ---

variable "ecr_repository_url" {
  description = "The URL of the shared ECR repository containing the application image"
  type        = string
}

variable "container_image_tag" {
  description = "The tag of the container image to deploy"
  type        = string
  default     = "latest"
}

variable "container_port" {
  description = "The port the container listens on"
  type        = number
  default     = 3000
}

variable "cpu" {
  description = "The number of CPU units for the Fargate task"
  type        = number
  default     = 1024
}

variable "memory" {
  description = "The amount of memory (in MiB) for the Fargate task"
  type        = number
  default     = 2048
}

variable "desired_count" {
  description = "The desired number of ECS tasks to run"
  type        = number
  default     = 2
}

variable "health_check_path" {
  description = "The path for the ALB health check"
  type        = string
  default     = "/health"
}

variable "enable_autoscaling" {
  description = "Whether to enable ECS service auto-scaling"
  type        = bool
  default     = true
}

variable "min_capacity" {
  description = "Minimum number of ECS tasks when autoscaling is enabled"
  type        = number
  default     = 2
}

variable "max_capacity" {
  description = "Maximum number of ECS tasks when autoscaling is enabled"
  type        = number
  default     = 10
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
