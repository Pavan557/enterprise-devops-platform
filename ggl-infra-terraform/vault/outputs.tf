output "vault_address" {
  value       = var.vault_address
  description = "Vault server URL endpoint"
}

output "kv_mount_path" {
  value       = var.kv_mount_path
  description = "Vault KV v2 mount path"
}

output "root_secret_path" {
  value       = "${var.kv_mount_path}/data/ggl/${var.environment}"
  description = "Root Vault secret path for the target environment"
}
