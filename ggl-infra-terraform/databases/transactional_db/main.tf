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
    vault = {
      source  = "hashicorp/vault"
      version = "~> 3.20"
    }
  }
}

resource "random_password" "db_password" {
  length  = 24
  special = false
}

resource "random_id" "suffix" {
  byte_length = 4
}

# Transactional Cloud SQL Instance for REST microservices
resource "google_sql_database_instance" "transactional" {
  name             = "ggl-${var.environment}-transactional-db-${random_id.suffix.hex}"
  database_version = "POSTGRES_15"
  region           = var.region

  settings {
    tier              = var.tier
    availability_type = "REGIONAL"
    disk_type         = "PD_SSD"
    disk_size         = 100
    disk_autoresize   = true

    # Enterprise Database Engine Flags
    database_flags {
      name  = "max_connections"
      value = var.max_connections
    }
    database_flags {
      name  = "log_connections"
      value = "on"
    }
    database_flags {
      name  = "log_disconnections"
      value = "on"
    }
    database_flags {
      name  = "autovacuum"
      value = "on"
    }

    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true
      start_time                     = "02:00"
    }

    ip_configuration {
      ipv4_enabled = false
      ssl_mode     = "ENCRYPTED_ONLY"
    }

    insights_config {
      query_insights_enabled  = true
      record_application_tags = true
    }
  }

  deletion_protection = var.environment == "prod" ? true : false
}

# Provision Logical Microservice Databases
resource "google_sql_database" "dbs" {
  for_each = toset(var.database_names)
  name     = each.key
  instance = google_sql_database_instance.transactional.name
}

# Create Dedicated Application Database User
resource "google_sql_user" "app_user" {
  name     = "app_user"
  instance = google_sql_database_instance.transactional.name
  password = random_password.db_password.result
}
