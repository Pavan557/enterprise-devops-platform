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
variable "tier" { type = string; default = "db-custom-4-16384" }
variable "database_names" { type = list(string); default = ["payment_db", "order_db", "user_db", "inventory_db"] }

resource "random_password" "db_password" {
  length  = 24
  special = false
}

resource "random_id" "suffix" { byte_length = 4 }

resource "google_sql_database_instance" "transactional" {
  name             = "ggl-prod-transactional-db-${random_id.suffix.hex}"
  database_version = "POSTGRES_15"
  region           = var.region

  settings {
    tier              = var.tier
    availability_type = "REGIONAL"
    disk_type         = "PD_SSD"
    disk_size         = 100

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

resource "google_sql_database" "dbs" {
  for_each = toset(var.database_names)
  name     = each.key
  instance = google_sql_database_instance.transactional.name
}

resource "google_sql_user" "app_user" {
  name     = "app_user"
  instance = google_sql_database_instance.transactional.name
  password = random_password.db_password.result
}

output "instance_name" { value = google_sql_database_instance.transactional.name }
output "private_ip" { value = google_sql_database_instance.transactional.private_ip_address }
output "username" { value = google_sql_user.app_user.name }
output "password" { value = random_password.db_password.result; sensitive = true }
output "connection_string" { value = "postgresql://${google_sql_user.app_user.name}:${random_password.db_password.result}@${google_sql_database_instance.transactional.private_ip_address}:5432/order_db"; sensitive = true }
