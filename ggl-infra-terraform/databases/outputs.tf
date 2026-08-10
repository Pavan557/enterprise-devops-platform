output "instance_name" {
  value       = google_sql_database_instance.main.name
  description = "The name of the Cloud SQL database instance"
}

output "private_ip" {
  value       = google_sql_database_instance.main.private_ip_address
  description = "Private IP address of the Cloud SQL instance"
}

output "databases" {
  value       = [for db in google_sql_database.databases : db.name]
  description = "List of provisioned logical databases"
}
