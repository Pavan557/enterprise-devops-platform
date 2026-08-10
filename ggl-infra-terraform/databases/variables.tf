variable "project_id" {
  type        = string
  description = "GCP Project ID"
  default     = "ggl-devops-prod"
}

variable "region" {
  type        = string
  description = "GCP Region for Cloud SQL instances"
  default     = "us-central1"
}

variable "db_instance_name" {
  type        = string
  description = "Primary Cloud SQL instance name"
  default     = "ggl-ai-vector-db-instance"
}

variable "database_version" {
  type        = string
  description = "Database engine version"
  default     = "POSTGRES_15"
}

variable "tier" {
  type        = string
  description = "Machine tier for database instance"
  default     = "db-custom-4-16384"
}

variable "database_names" {
  type        = list(string)
  description = "List of logical database names for AI platform"
  default     = ["ai_vector_db", "agent_audit_db", "eval_analytics_db"]
}
