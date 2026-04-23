variable "project_name" {
  description = "Project name for tagging"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g., dev, stage, prod)"
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs where the ALB will be placed"
  type        = list(string)
}

variable "enable_https" {
  description = "Whether to enable HTTPS listener with ACM certificate"
  type        = bool
  default     = false
}

variable "certificate_arn" {
  description = "The ARN of the ACM certificate for HTTPS. Required when enable_https is true."
  type        = string
  default     = ""
}
