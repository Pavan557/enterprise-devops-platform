output "service_account_emails" {
  value       = { for k, sa in google_service_account.service_accounts : k => sa.email }
  description = "Map of created GCP Service Account emails"
}

output "service_account_ids" {
  value       = { for k, sa in google_service_account.service_accounts : k => sa.name }
  description = "Map of created GCP Service Account resource IDs"
}
