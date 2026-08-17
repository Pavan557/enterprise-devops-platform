# Write GKE Cluster endpoint & CA certificate directly to Vault
resource "vault_kv_secret_v2" "gke_secrets" {
  mount               = "secret"
  name                = "ggl/prod/gke"
  cas                 = 1
  delete_all_versions = true

  data_json = jsonencode({
    cluster_name           = google_container_cluster.primary.name
    cluster_endpoint       = google_container_cluster.primary.endpoint
    cluster_ca_certificate = google_container_cluster.primary.master_auth[0].cluster_ca_certificate
    cpu_node_pool          = google_container_node_pool.cpu_pool.name
    gpu_node_pool          = google_container_node_pool.gpu_pool.name
    spot_node_pool         = google_container_node_pool.spot_pool.name
  })
}
