# Staging / Non-Prod Infrastructure & GKE Cluster Terraform Variables (Cost-Optimized Scale-to-Zero)
project_id       = "ggl-devops-staging"
region           = "us-central1"
cluster_name     = "ggl-staging-genai-gke-cluster"
db_instance_name = "ggl-staging-ai-vector-db"
namespace_name   = "staging-apps"
domain_name      = "staging-ai.internal.ggl.cloud"

# Multi-AZ Node Distribution Across Availability Zones
node_locations = [
  "us-central1-a",
  "us-central1-b",
  "us-central1-c"
]

# Network & VPC Subnet CIDR Specifications
network_name             = "projects/ggl-devops-staging/global/networks/ggl-vpc-staging"
subnetwork_name          = "projects/ggl-devops-staging/regions/us-central1/subnetworks/ggl-subnet-gke-staging"
cluster_ipv4_cidr_block  = "/16"
services_ipv4_cidr_block = "/20"
master_ipv4_cidr_block  = "172.16.1.0/28"

# Node Auto-Provisioning (NAP) Enabled for Staging (Scale to 0 nodes when idle)
enable_nap = true

# Tiered Node Pool Configurations
cpu_node_pool = {
  name         = "cpu-node-pool-staging"
  machine_type = "e2-standard-2"
  min_nodes    = 0
  max_nodes    = 4
}

gpu_node_pool = {
  name         = "gpu-node-pool-staging"
  machine_type = "n1-standard-4"
  gpu_type     = "nvidia-tesla-t4"
  min_nodes    = 0
  max_nodes    = 2
}

spot_node_pool = {
  name         = "spot-node-pool-staging"
  machine_type = "e2-standard-4"
  min_nodes    = 0
  max_nodes    = 8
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
