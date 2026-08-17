# Write Workload Identity binding mappings directly to Vault
resource "vault_kv_secret_v2" "workload_identity_secrets" {
  mount               = "secret"
  name                = "ggl/prod/workload_identity"
  cas                 = 1
  delete_all_versions = true

  data_json = jsonencode({
    for k, b in google_service_account_iam_member.workload_identity_bindings : k => b.member
  })
}
