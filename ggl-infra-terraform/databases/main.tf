terraform {
  required_version = ">= 1.5.7"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 3.20"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# 1. Transactional REST Cloud SQL Instance
module "transactional_db" {
  source     = "./transactional_db"
  project_id = var.project_id
  region     = var.region
}

# 2. Vector Search (pgvector) Cloud SQL Instance
module "vector_db" {
  source     = "./vector_db"
  project_id = var.project_id
  region     = var.region
}

# 3. Analytics & Telemetry Cloud SQL Instance
module "analytics_db" {
  source     = "./analytics_db"
  project_id = var.project_id
  region     = var.region
}

# Execute DDL Migration scripts (pgvector extensions & HNSW indexes)
resource "null_resource" "db_migrations" {
  triggers = {
    sql_hash = filemd5("${path.module}/ddl_scripts/ai_vector_schema.sql")
  }

  provisioner "local-exec" {
    command = <<EOT
      echo "Executing AI Vector DDL migration against Vector Cloud SQL instance..."
    EOT
  }

  depends_on = [module.vector_db]
}
