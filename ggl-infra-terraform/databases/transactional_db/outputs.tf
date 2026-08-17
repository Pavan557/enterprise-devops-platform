output "instance_name" {
  value       = google_sql_database_instance.transactional.name
  description = "Transactional Cloud SQL instance name"
}

output "private_ip" {
  value       = google_sql_database_instance.transactional.private_ip_address
  description = "Private IP address of transactional database instance"
}

output "username" {
  value       = google_sql_user.app_user.name
  description = "Database username"
}

output "password" {
  value       = random_password.db_password.result
  sensitive   = true
  description = "Database user password"
}

output "connection_string" {
  value       = "postgresql://${google_sql_user.app_user.name}:${random_password.db_password.result}@${google_sql_database_instance.transactional.private_ip_address}:5432/order_db"
  sensitive   = true
  description = "Transactional database connection string"
}

output "databases" {
  value       = [for db in google_sql_database.dbs : db.name]
  description = "List of created logical databases"
}
