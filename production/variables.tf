variable "project_id" {
  description = "The ID of the project"
  type        = string
}

variable "region" {
  description = "The region for the resources"
  type        = string
}

variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "machine_type" {
  description = "Machine type for instances (better for production)"
  type        = string
  default     = "e2-medium"
}

variable "min_replicas" {
  description = "Minimum number of replicas"
  type        = number
  default     = 2
}

variable "max_replicas" {
  description = "Maximum number of replicas"
  type        = number
  default     = 5
}

variable "preemptible" {
  description = "Whether instances should be preemptible (not recommended for production)"
  type        = bool
  default     = false  # Production should use standard instances
}
