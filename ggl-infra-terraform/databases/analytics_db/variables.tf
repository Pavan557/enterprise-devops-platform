variable "project_id" {
  type        = string
  description = "GCP Project ID"
  default     = "ggl-devops-prod"
}

variable "region" {
  type        = string
  description = "GCP Region"
  default     = "us-central1"
}

variable "environment" {
  type        = string
  description = "Environment name (prod or staging)"
  default     = "prod"
}

variable "tier" {
  type        = string
  description = "Cloud SQL machine tier for analytics & audit workloads"
  default     = "db-custom-8-32768"
}

variable "max_connections" {
  type        = string
  description = "PostgreSQL max_connections for analytics query engine"
  default     = "150"
}
