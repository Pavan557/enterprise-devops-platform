# Production Infrastructure & GKE Cluster Terraform Variables
project_id       = "ggl-devops-prod"
region           = "us-central1"
cluster_name     = "ggl-prod-genai-gke-cluster"
db_instance_name = "ggl-prod-ai-vector-db"
namespace_name   = "prod-apps"
domain_name      = "ai.internal.ggl.cloud"

# Multi-AZ Node Distribution Across 3 Availability Zones
node_locations = [
  "us-central1-a",
  "us-central1-b",
  "us-central1-c"
]

# Network & VPC Subnet CIDR Specifications
network_name             = "projects/ggl-devops-prod/global/networks/ggl-vpc-main"
subnetwork_name          = "projects/ggl-devops-prod/regions/us-central1/subnetworks/ggl-subnet-gke"
cluster_ipv4_cidr_block  = "/16"
services_ipv4_cidr_block = "/20"
master_ipv4_cidr_block  = "172.16.0.0/28"

# Node Auto-Provisioning (NAP)
enable_nap = false

# Tiered Node Pool Configurations
cpu_node_pool = {
  name         = "cpu-node-pool"
  machine_type = "e2-standard-4"
  min_nodes    = 2
  max_nodes    = 10
}

gpu_node_pool = {
  name         = "gpu-node-pool"
  machine_type = "g2-standard-8"
  gpu_type     = "nvidia-l4"
  min_nodes    = 0
  max_nodes    = 4
}

spot_node_pool = {
  name         = "spot-node-pool"
  machine_type = "e2-standard-8"
  min_nodes    = 1
  max_nodes    = 20
}

# Microservices Workload Identity Binding List
services = [
  "llm-gateway",
  "prompt-orchestrator",
  "vector-ingestion",
  "model-eval-analytics",
  "otel-collector",
  "langsmith-observability",
  "nemo-guardrails",
  "agent-tool-registry"
]
