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
  description = "Cloud SQL machine tier for pgvector search"
  default     = "db-custom-4-16384"
}

variable "max_connections" {
  type        = string
  description = "PostgreSQL max_connections for pgvector worker pool"
  default     = "250"
}

variable "maintenance_work_mem" {
  type        = string
  description = "PostgreSQL maintenance_work_mem flag for fast HNSW index builds (kB)"
  default     = "1048576" # 1GB RAM for HNSW vector index construction
}

variable "shared_buffers" {
  type        = string
  description = "PostgreSQL shared_buffers flag for vector search cache (kB)"
  default     = "4194304" # 4GB RAM shared buffer
}
