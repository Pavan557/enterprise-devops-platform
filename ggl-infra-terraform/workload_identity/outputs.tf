output "kubernetes_service_accounts" {
  value       = { for k, sa in kubernetes_service_account.ksas : k => sa.metadata[0].name }
  description = "Map of created Kubernetes Service Accounts"
}

output "workload_identity_members" {
  value       = { for k, b in google_service_account_iam_member.workload_identity_bindings : k => b.member }
  description = "Map of Workload Identity IAM members"
}
