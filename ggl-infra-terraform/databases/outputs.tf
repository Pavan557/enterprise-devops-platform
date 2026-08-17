output "transactional_db_ip" {
  value       = module.transactional_db.private_ip
  description = "Private IP of transactional Cloud SQL instance"
}

output "vector_db_ip" {
  value       = module.vector_db.private_ip
  description = "Private IP of vector pgvector Cloud SQL instance"
}

output "analytics_db_ip" {
  value       = module.analytics_db.private_ip
  description = "Private IP of analytics Cloud SQL instance"
}

output "vector_db_connection_string" {
  value       = module.vector_db.connection_string
  sensitive   = true
  description = "Connection string for vector database"
}
