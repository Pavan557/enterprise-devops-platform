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
  description = "Cloud SQL machine tier for transactional workloads"
  default     = "db-custom-4-16384"
}

variable "max_connections" {
  type        = string
  description = "PostgreSQL max_connections database flag"
  default     = "500"
}

variable "database_names" {
  type        = list(string)
  description = "List of REST microservice logical databases"
  default     = ["payment_db", "order_db", "user_db", "inventory_db"]
}
