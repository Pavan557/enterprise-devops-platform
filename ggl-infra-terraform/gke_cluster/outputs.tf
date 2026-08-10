output "cluster_name" {
  value       = google_container_cluster.primary.name
  description = "The name of the GKE cluster"
}

output "cluster_endpoint" {
  value       = google_container_cluster.primary.endpoint
  description = "The IP address of the GKE cluster master endpoint"
}

output "cluster_ca_certificate" {
  value       = google_container_cluster.primary.master_auth[0].cluster_ca_certificate
  sensitive   = true
  description = "Base64 encoded public certificate for GKE cluster master"
}

output "cpu_node_pool_name" {
  value       = google_container_node_pool.cpu_pool.name
  description = "Baseline CPU node pool name"
}

output "gpu_node_pool_name" {
  value       = google_container_node_pool.gpu_pool.name
  description = "Dedicated GPU node pool name"
}

output "spot_node_pool_name" {
  value       = google_container_node_pool.spot_pool.name
  description = "Preemptible / Spot node pool name"
}
