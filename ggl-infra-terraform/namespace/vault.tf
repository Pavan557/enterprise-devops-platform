# Read dynamic runtime credentials from Vault
data "vault_kv_secret_v2" "runtime_credentials" {
  mount = "secret"
  name  = "ggl/prod/credentials"
}

# Read isolated database credentials from dedicated submodules
data "vault_kv_secret_v2" "transactional_db" {
  mount = "secret"
  name  = "ggl/prod/databases/transactional"
}

data "vault_kv_secret_v2" "vector_db" {
  mount = "secret"
  name  = "ggl/prod/databases/vector"
}

data "vault_kv_secret_v2" "analytics_db" {
  mount = "secret"
  name  = "ggl/prod/databases/analytics"
}
