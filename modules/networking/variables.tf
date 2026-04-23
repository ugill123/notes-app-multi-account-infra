variable "environment" {
  description = "The environment name (e.g., dev, stage, prod)"
  type        = string
}

variable "project_name" {
  description = "The name of the project to use for resource naming"
  type        = string
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string
}

variable "azs" {
  description = "List of Availability Zones to use (e.g., ['us-east-1a', 'us-east-1b'])"
  type        = list(string)
}

variable "public_subnets" {
  description = "List of public subnet CIDR blocks for ALB"
  type        = list(string)
}

variable "private_app_subnets" {
  description = "List of private subnet CIDR blocks for ECS containers"
  type        = list(string)
}

variable "private_db_subnets" {
  description = "List of private subnet CIDR blocks for RDS databases"
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "Should be true if you want to provision a single shared NAT Gateway to save costs, false for High Availability"
  type        = bool
  default     = true
}

variable "enable_vpc_flow_logs" {
  description = "Whether to enable VPC Flow Logs to CloudWatch"
  type        = bool
  default     = false
}

variable "flow_log_retention_in_days" {
  description = "Number of days to retain VPC Flow Logs in CloudWatch"
  type        = number
  default     = 14
}
