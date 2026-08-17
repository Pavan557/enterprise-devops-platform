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

variable "transactional_tier" {
  type        = string
  description = "Cloud SQL machine tier for transactional database"
  default     = "db-custom-4-16384"
}

variable "vector_tier" {
  type        = string
  description = "Cloud SQL machine tier for vector pgvector database"
  default     = "db-custom-4-16384"
}

variable "analytics_tier" {
  type        = string
  description = "Cloud SQL machine tier for analytics database"
  default     = "db-custom-8-32768"
}
