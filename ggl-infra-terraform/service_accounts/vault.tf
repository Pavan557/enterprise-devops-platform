# Write GCP Service Account Emails directly to Vault
resource "vault_kv_secret_v2" "service_account_secrets" {
  mount               = "secret"
  name                = "ggl/prod/service_accounts"
  cas                 = 1
  delete_all_versions = true

  data_json = jsonencode({
    for k, sa in google_service_account.service_accounts : k => sa.email
  })
}
