variable "environment" {
  type        = string
  description = "Environment name (prod or staging)"
  default     = "prod"
}

variable "vault_address" {
  type        = string
  description = "Vault server URL endpoint"
  default     = "https://vault.ai.internal.ggl.cloud:8200"
}

variable "kv_mount_path" {
  type        = string
  description = "Vault KV version 2 secret engine mount path"
  default     = "secret"
}
