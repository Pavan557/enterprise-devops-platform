# Dedicated Vault secret writer for vector database credentials
resource "vault_kv_secret_v2" "vector_db_secrets" {
  mount               = "secret"
  name                = "ggl/${var.environment}/databases/vector"
  cas                 = 1
  delete_all_versions = true

  data_json = jsonencode({
    instance_name        = google_sql_database_instance.vector.name
    private_ip           = google_sql_database_instance.vector.private_ip_address
    username             = google_sql_user.vector_user.name
    password             = random_password.vector_db_password.result
    connection_string    = "postgresql://${google_sql_user.vector_user.name}:${random_password.vector_db_password.result}@${google_sql_database_instance.vector.private_ip_address}:5432/ai_vector_db"
    max_connections      = var.max_connections
    maintenance_work_mem = var.maintenance_work_mem
  })
}
