variable "project_name" {
  description = "The name of the project for resource naming"
  type        = string
}

variable "environment" {
  description = "The environment name (e.g., dev, staging, prod)"
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC where ECS resources will be created"
  type        = string
}

variable "private_app_subnet_ids" {
  description = "List of private app subnet IDs where ECS tasks will run"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "The security group ID of the ALB to allow inbound traffic from"
  type        = string
}

variable "alb_listener_arn" {
  description = "The ARN of the ALB HTTP/HTTPS listener to attach target group rules"
  type        = string
}

variable "ecr_repository_url" {
  description = "The URL of the ECR repository containing the application image"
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
  description = "The number of CPU units for the Fargate task (256, 512, 1024, 2048, 4096)"
  type        = number
  default     = 256
}

variable "memory" {
  description = "The amount of memory (in MiB) for the Fargate task"
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "The desired number of ECS tasks to run"
  type        = number
  default     = 1
}

variable "health_check_path" {
  description = "The path for the ALB health check"
  type        = string
  default     = "/health"
}

variable "db_secret_arn" {
  description = "The ARN of the Secrets Manager secret containing DB credentials"
  type        = string
}

variable "db_endpoint" {
  description = "The RDS database connection endpoint"
  type        = string
}

variable "enable_autoscaling" {
  description = "Whether to enable ECS service auto-scaling"
  type        = bool
  default     = false
}

variable "min_capacity" {
  description = "Minimum number of ECS tasks when autoscaling is enabled"
  type        = number
  default     = 1
}

variable "max_capacity" {
  description = "Maximum number of ECS tasks when autoscaling is enabled"
  type        = number
  default     = 4
}

variable "cpu_target_value" {
  description = "Target CPU utilization percentage for autoscaling"
  type        = number
  default     = 70
}
