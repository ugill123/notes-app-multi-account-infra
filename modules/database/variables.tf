variable "project_name" {
  description = "The name of the project for resource naming"
  type        = string
}

variable "environment" {
  description = "The environment name (e.g., dev, stage, prod) for resource naming"
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC where the database security group will be created"
  type        = string
}

variable "private_db_subnet_ids" {
  description = "List of private subnet IDs where the database will be physically placed"
  type        = list(string)
}

variable "private_app_subnet_cidrs" {
  description = "List of CIDR blocks of the app subnets allowed to connect to the database"
  type        = list(string)
}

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

variable "engine_version" {
  description = "The PostgreSQL engine version (use major version only, e.g. '15', to let AWS manage minor versions)"
  type        = string
  default     = "15"
}

variable "deletion_protection" {
  description = "If true, the database cannot be deleted. Should be true for production."
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "If true, no final snapshot is created when the database is deleted. Should be false for production."
  type        = bool
  default     = true
}

variable "final_snapshot_identifier" {
  description = "The name of the final snapshot when the database is deleted (only used when skip_final_snapshot is false)"
  type        = string
  default     = null
}

variable "secret_recovery_window_in_days" {
  description = "Number of days Secrets Manager waits before permanently deleting a secret. Use 0 for dev, 30 for prod."
  type        = number
  default     = 0
}
