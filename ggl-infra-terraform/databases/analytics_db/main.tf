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

variable "project_id" { type = string }
variable "region" { type = string }
variable "tier" { type = string; default = "db-custom-8-32768" }

resource "random_password" "analytics_db_password" {
  length  = 24
  special = false
}

resource "random_id" "suffix" { byte_length = 4 }

resource "google_sql_database_instance" "analytics" {
  name             = "ggl-prod-analytics-db-${random_id.suffix.hex}"
  database_version = "POSTGRES_15"
  region           = var.region

  settings {
    tier              = var.tier
    availability_type = "REGIONAL"
    disk_type         = "PD_SSD"
    disk_size         = 300

    backup_configuration {
      enabled                        = true
      point_in_time_recovery_enabled = true
    }

    ip_configuration {
      ipv4_enabled = false
      ssl_mode     = "ENCRYPTED_ONLY"
    }
  }
  deletion_protection = false
}

resource "google_sql_database" "eval_analytics_db" {
  name     = "eval_analytics_db"
  instance = google_sql_database_instance.analytics.name
}

resource "google_sql_user" "analytics_user" {
  name     = "analytics_user"
  instance = google_sql_database_instance.analytics.name
  password = random_password.analytics_db_password.result
}

output "instance_name" { value = google_sql_database_instance.analytics.name }
output "private_ip" { value = google_sql_database_instance.analytics.private_ip_address }
output "username" { value = google_sql_user.analytics_user.name }
output "password" { value = random_password.analytics_db_password.result; sensitive = true }
output "connection_string" { value = "postgresql://${google_sql_user.analytics_user.name}:${random_password.analytics_db_password.result}@${google_sql_database_instance.analytics.private_ip_address}:5432/eval_analytics_db"; sensitive = true }
