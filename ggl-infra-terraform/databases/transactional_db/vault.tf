# Dedicated Vault secret writer for transactional database credentials
resource "vault_kv_secret_v2" "transactional_db_secrets" {
  mount               = "secret"
  name                = "ggl/${var.environment}/databases/transactional"
  cas                 = 1
  delete_all_versions = true

  data_json = jsonencode({
    instance_name     = google_sql_database_instance.transactional.name
    private_ip        = google_sql_database_instance.transactional.private_ip_address
    username          = google_sql_user.app_user.name
    password          = random_password.db_password.result
    connection_string = "postgresql://${google_sql_user.app_user.name}:${random_password.db_password.result}@${google_sql_database_instance.transactional.private_ip_address}:5432/order_db"
    max_connections   = var.max_connections
  })
}
