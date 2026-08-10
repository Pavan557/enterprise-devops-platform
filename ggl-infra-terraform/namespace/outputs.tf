output "namespace_name" {
  value       = kubernetes_namespace.ns.metadata[0].name
  description = "Created Kubernetes namespace name"
}

output "central_secret_name" {
  value       = kubernetes_secret.central_secrets.metadata[0].name
  description = "Central Vault secrets Kubernetes Secret name"
}

output "gcs_bucket_name" {
  value       = google_storage_bucket.ns_buckets.name
  description = "GCS bucket name for namespace assets"
}
