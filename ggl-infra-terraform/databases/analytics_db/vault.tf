# Dedicated Vault secret writer for analytics database credentials
resource "vault_kv_secret_v2" "analytics_db_secrets" {
  mount               = "secret"
  name                = "ggl/${var.environment}/databases/analytics"
  cas                 = 1
  delete_all_versions = true

  data_json = jsonencode({
    instance_name     = google_sql_database_instance.analytics.name
    private_ip        = google_sql_database_instance.analytics.private_ip_address
    username          = google_sql_user.analytics_user.name
    password          = random_password.analytics_db_password.result
    connection_string = "postgresql://${google_sql_user.analytics_user.name}:${random_password.analytics_db_password.result}@${google_sql_database_instance.analytics.private_ip_address}:5432/eval_analytics_db"
    max_connections   = var.max_connections
  })
}
