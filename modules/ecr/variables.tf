variable "project_name" {
  description = "The name of the project for resource naming"
  type        = string
}

variable "environment" {
  description = "The environment name (e.g., shared, dev, staging, prod)"
  type        = string
}

variable "image_tag_mutability" {
  description = "The tag mutability setting for the repository (MUTABLE or IMMUTABLE)"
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

variable "cross_account_arns" {
  description = "List of AWS account ARNs (or root ARNs) allowed to pull images from this repository"
  type        = list(string)
  default     = []
}

variable "force_delete" {
  description = "Whether to delete the repository even if it contains images"
  type        = bool
  default     = false
}
