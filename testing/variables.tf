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
  description = "Machine type for instances (cheaper for testing)"
  type        = string
  default     = "e2-micro"
}

variable "min_replicas" {
  description = "Minimum number of replicas"
  type        = number
  default     = 1
}

variable "max_replicas" {
  description = "Maximum number of replicas"
  type        = number
  default     = 2
}

variable "preemptible" {
  description = "Whether instances should be preemptible (cheaper for testing)"
  type        = bool
  default     = true  # Use preemptible instances for cost savings in testing
}
