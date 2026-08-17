terraform {
  required_version = ">= 1.5.7"
  required_providers {
    vault = {
      source  = "hashicorp/vault"
      version = "~> 3.20"
    }
  }
}

provider "vault" {
  address = var.vault_address
}

# Define root enterprise KV v2 secret path structure: secret/data/ggl/<env>
resource "vault_mount" "kvv2" {
  path        = var.kv_mount_path
  type        = "kv"
  options     = { version = "2" }
  description = "Enterprise GenAI Platform KV Version 2 Secret Engine"
}
