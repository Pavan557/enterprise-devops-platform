output "instance_name" {
  value       = google_sql_database_instance.analytics.name
  description = "Analytics Cloud SQL instance name"
}

output "private_ip" {
  value       = google_sql_database_instance.analytics.private_ip_address
  description = "Private IP address of analytics database instance"
}

output "username" {
  value       = google_sql_user.analytics_user.name
  description = "Analytics database username"
}

output "password" {
  value       = random_password.analytics_db_password.result
  sensitive   = true
  description = "Analytics database user password"
}

output "connection_string" {
  value       = "postgresql://${google_sql_user.analytics_user.name}:${random_password.analytics_db_password.result}@${google_sql_database_instance.analytics.private_ip_address}:5432/eval_analytics_db"
  sensitive   = true
  description = "Analytics database connection string"
}
