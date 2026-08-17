# Write GCP Service Account Emails & Master DevOps Admin SA directly to Vault
resource "vault_kv_secret_v2" "service_account_secrets" {
  mount               = "secret"
  name                = "ggl/prod/service_accounts"
  cas                 = 1
  delete_all_versions = true

  data_json = jsonencode({
    sa_devops_admin_email = "sa-devops-admin@${var.project_id}.iam.gserviceaccount.com"
    sa_emails = {
      for k, sa in google_service_account.service_accounts : k => sa.email
    }
  })
}
