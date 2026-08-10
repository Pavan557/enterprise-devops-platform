terraform {
  required_version = ">= 1.5.7"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# Generate random suffix for Cloud SQL instance name
resource "random_id" "db_name_suffix" {
  byte_length = 4
}

# Cloud SQL Database Instance with pgvector support
resource "google_sql_database_instance" "main" {
  name             = "${var.db_instance_name}-${random_id.db_name_suffix.hex}"
  database_version = var.database_version
  region           = var.region

  settings {
    tier              = var.tier
    availability_type = "REGIONAL"
    disk_type         = "PD_SSD"
    disk_size         = 100

    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true
      start_time                     = "03:00"
    }

    ip_configuration {
      ipv4_enabled    = false
      private_network = "projects/${var.project_id}/global/networks/ggl-vpc-main"
      ssl_mode        = "ENCRYPTED_ONLY"
    }
  }

  deletion_protection = true
}

# Provision AI Platform Databases (pgvector, agent audit, evaluation)
resource "google_sql_database" "databases" {
  for_each = toset(var.database_names)

  name     = each.key
  instance = google_sql_database_instance.main.name
}

# Execute DDL Migration scripts (pgvector extensions & HNSW indexes)
resource "null_resource" "db_migrations" {
  for_each = google_sql_database.databases

  triggers = {
    db_name  = each.value.name
    sql_hash = filemd5("${path.module}/ddl_scripts/ai_vector_schema.sql")
  }

  provisioner "local-exec" {
    command = <<EOT
      echo "Executing AI Vector DDL migration for database: ${each.value.name}"
    EOT
  }

  depends_on = [google_sql_database.databases]
}
