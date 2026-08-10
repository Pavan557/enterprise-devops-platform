terraform {
  required_version = ">= 1.5.7"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# 1. GKE Cluster Control Plane (Parameterized via tfvars)
resource "google_container_cluster" "primary" {
  name     = var.cluster_name
  location = var.region

  remove_default_node_pool = true
  initial_node_count       = 1

  network    = var.network_name
  subnetwork = var.subnetwork_name

  ip_allocation_policy {
    cluster_ipv4_cidr_block  = var.cluster_ipv4_cidr_block
    services_ipv4_cidr_block = var.services_ipv4_cidr_block
  }

  # Enable GKE Workload Identity
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  # Node Auto-Provisioning (NAP) configuration
  cluster_autoscaling {
    enabled = var.enable_nap

    dynamic "auto_provisioning_defaults" {
      for_each = var.enable_nap ? [1] : []
      content {
        service_account = "default"
        oauth_scopes = [
          "https://www.googleapis.com/auth/cloud-platform"
        ]
      }
    }
  }

  release_channel {
    channel = "REGULAR"
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = var.master_ipv4_cidr_block
  }

  deletion_protection = false
}

# 2. Parameterized Baseline CPU Node Pool
resource "google_container_node_pool" "cpu_pool" {
  name       = var.cpu_node_pool.name
  location   = var.region
  cluster    = google_container_cluster.primary.name
  node_count = var.cpu_node_pool.min_nodes

  autoscaling {
    min_node_count = var.cpu_node_pool.min_nodes
    max_node_count = var.cpu_node_pool.max_nodes
  }

  node_config {
    preemptible  = false
    machine_type = var.cpu_node_pool.machine_type
    disk_size_gb = 100
    disk_type    = "pd-ssd"

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    labels = {
      "cloud.google.com/gke-nodepool" = var.cpu_node_pool.name
      "role"                          = "microservices"
    }
  }
}

# 3. Parameterized Dedicated GPU Node Pool (Local LLM / Embedding Inference)
resource "google_container_node_pool" "gpu_pool" {
  name       = var.gpu_node_pool.name
  location   = var.region
  cluster    = google_container_cluster.primary.name
  node_count = var.gpu_node_pool.min_nodes

  autoscaling {
    min_node_count = var.gpu_node_pool.min_nodes
    max_node_count = var.gpu_node_pool.max_nodes
  }

  node_config {
    machine_type = var.gpu_node_pool.machine_type
    disk_size_gb = 200
    disk_type    = "pd-ssd"

    guest_accelerator {
      type  = var.gpu_node_pool.gpu_type
      count = 1
    }

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    labels = {
      "cloud.google.com/gke-nodepool" = var.gpu_node_pool.name
      "accelerator"                   = var.gpu_node_pool.gpu_type
    }

    taint {
      key    = "nvidia.com/gpu"
      value  = "present"
      effect = "NO_SCHEDULE"
    }
  }

  depends_on = [google_container_cluster.primary]
}

# 4. Parameterized Spot Node Pool (Preemptible Spark Batch Vector Indexer)
resource "google_container_node_pool" "spot_pool" {
  name       = var.spot_node_pool.name
  location   = var.region
  cluster    = google_container_cluster.primary.name
  node_count = var.spot_node_pool.min_nodes

  autoscaling {
    min_node_count = var.spot_node_pool.min_nodes
    max_node_count = var.spot_node_pool.max_nodes
  }

  node_config {
    spot         = true
    machine_type = var.spot_node_pool.machine_type
    disk_size_gb = 150
    disk_type    = "pd-balanced"

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]

    labels = {
      "cloud.google.com/gke-nodepool" = var.spot_node_pool.name
      "role"                          = "spark-indexer"
    }

    taint {
      key    = "workload"
      value  = "spark-batch"
      effect = "NO_SCHEDULE"
    }
  }

  depends_on = [google_container_cluster.primary]
}
