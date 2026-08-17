output "instance_name" {
  value       = google_sql_database_instance.vector.name
  description = "Vector Cloud SQL instance name"
}

output "private_ip" {
  value       = google_sql_database_instance.vector.private_ip_address
  description = "Private IP address of vector database instance"
}

output "username" {
  value       = google_sql_user.vector_user.name
  description = "Vector database username"
}

output "password" {
  value       = random_password.vector_db_password.result
  sensitive   = true
  description = "Vector database user password"
}

output "connection_string" {
  value       = "postgresql://${google_sql_user.vector_user.name}:${random_password.vector_db_password.result}@${google_sql_database_instance.vector.private_ip_address}:5432/ai_vector_db"
  sensitive   = true
  description = "Vector database connection string"
}
