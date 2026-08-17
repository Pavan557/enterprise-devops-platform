# Master Vault secret writer aggregating all database submodules
resource "vault_kv_secret_v2" "master_db_secrets" {
  mount               = "secret"
  name                = "ggl/${var.environment}/databases"
  cas                 = 1
  delete_all_versions = true

  data_json = jsonencode({
    transactional_db_instance          = module.transactional_db.instance_name
    transactional_db_ip                = module.transactional_db.private_ip
    transactional_db_user              = module.transactional_db.username
    transactional_db_password          = module.transactional_db.password
    transactional_db_connection_string = module.transactional_db.connection_string

    vector_db_instance                 = module.vector_db.instance_name
    vector_db_ip                       = module.vector_db.private_ip
    vector_db_user                     = module.vector_db.username
    vector_db_password                 = module.vector_db.password
    vector_db_connection_string        = module.vector_db.connection_string

    analytics_db_instance              = module.analytics_db.instance_name
    analytics_db_ip                    = module.analytics_db.private_ip
    analytics_db_user                  = module.analytics_db.username
    analytics_db_password              = module.analytics_db.password
    analytics_db_connection_string     = module.analytics_db.connection_string
  })
}
