terraform {
  required_version = ">= 1.5.7"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 3.20"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# 1. Dedicated Minimal GCP Service Account for GKE Nodes (CIS Benchmark Compliance)
resource "google_service_account" "gke_node_sa" {
  account_id   = "gke-node-sa"
  display_name = "Dedicated Minimal GKE Node Service Account"
  description  = "Least-privilege Service Account attached to GKE node pools, replacing default compute SA"
}

# Minimal IAM Role Bindings for GKE Node SA
resource "google_project_iam_member" "node_logging" {
  project = var.project_id
  role    = "roles/logging.logWriter"
  member  = "serviceAccount:${google_service_account.gke_node_sa.email}"
}

resource "google_project_iam_member" "node_monitoring" {
  project = var.project_id
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${google_service_account.gke_node_sa.email}"
}

resource "google_project_iam_member" "node_metadata" {
  project = var.project_id
  role    = "roles/stackdriver.resourceMetadata.writer"
  member  = "serviceAccount:${google_service_account.gke_node_sa.email}"
}

# 2. GKE Regional Control Plane & Multi-Zone Node Distribution
resource "google_container_cluster" "primary" {
  name           = var.cluster_name
  location       = var.region
  node_locations = var.node_locations # Replicates worker nodes across us-central1-a, us-central1-b, us-central1-c

  remove_default_node_pool = true
  initial_node_count       = 1

  network    = var.network_name
  subnetwork = var.subnetwork_name

  ip_allocation_policy {
    cluster_ipv4_cidr_block  = var.cluster_ipv4_cidr_block
    services_ipv4_cidr_block = var.services_ipv4_cidr_block
  }

  # Enable GKE Workload Identity & Metadata Concealment
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  # Hardened Security Controls
  enable_shielded_nodes = true

  # Node Auto-Provisioning (NAP) configuration
  cluster_autoscaling {
    enabled = var.enable_nap

    dynamic "auto_provisioning_defaults" {
      for_each = var.enable_nap ? [1] : []
      content {
        service_account = google_service_account.gke_node_sa.email
        oauth_scopes = [
          "https://www.googleapis.com/auth/logging.write",
          "https://www.googleapis.com/auth/monitoring",
          "https://www.googleapis.com/auth/devstorage.read_only"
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

  deletion_protection = var.environment == "prod" ? true : false
}

# 3. Parameterized Multi-Zone Baseline CPU Node Pool
resource "google_container_node_pool" "cpu_pool" {
  name           = var.cpu_node_pool.name
  location       = var.region
  node_locations = var.node_locations
  cluster        = google_container_cluster.primary.name
  node_count     = var.cpu_node_pool.min_nodes

  autoscaling {
    min_node_count = var.cpu_node_pool.min_nodes
    max_node_count = var.cpu_node_pool.max_nodes
  }

  node_config {
    preemptible     = false
    machine_type    = var.cpu_node_pool.machine_type
    disk_size_gb    = 100
    disk_type       = "pd-ssd"
    service_account = google_service_account.gke_node_sa.email

    # Scoped Minimal OAuth Scopes (cloud-platform scope REMOVED)
    oauth_scopes = [
      "https://www.googleapis.com/auth/logging.write",
      "https://www.googleapis.com/auth/monitoring",
      "https://www.googleapis.com/auth/devstorage.read_only"
    ]

    # Enforce Workload Identity Metadata Concealment (Blocks Legacy Compute Metadata)
    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    # Shielded Instance Configuration
    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }

    labels = {
      "cloud.google.com/gke-nodepool" = var.cpu_node_pool.name
      "role"                          = "microservices"
    }
  }
}

# 4. Parameterized Multi-Zone Dedicated GPU Node Pool
resource "google_container_node_pool" "gpu_pool" {
  name           = var.gpu_node_pool.name
  location       = var.region
  node_locations = var.node_locations
  cluster        = google_container_cluster.primary.name
  node_count     = var.gpu_node_pool.min_nodes

  autoscaling {
    min_node_count = var.gpu_node_pool.min_nodes
    max_node_count = var.gpu_node_pool.max_nodes
  }

  node_config {
    machine_type    = var.gpu_node_pool.machine_type
    disk_size_gb    = 200
    disk_type       = "pd-ssd"
    service_account = google_service_account.gke_node_sa.email

    guest_accelerator {
      type  = var.gpu_node_pool.gpu_type
      count = 1
    }

    oauth_scopes = [
      "https://www.googleapis.com/auth/logging.write",
      "https://www.googleapis.com/auth/monitoring",
      "https://www.googleapis.com/auth/devstorage.read_only"
    ]

    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }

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

# 5. Parameterized Multi-Zone Spot Node Pool
resource "google_container_node_pool" "spot_pool" {
  name           = var.spot_node_pool.name
  location       = var.region
  node_locations = var.node_locations
  cluster        = google_container_cluster.primary.name
  node_count     = var.spot_node_pool.min_nodes

  autoscaling {
    min_node_count = var.spot_node_pool.min_nodes
    max_node_count = var.spot_node_pool.max_nodes
  }

  node_config {
    spot            = true
    machine_type    = var.spot_node_pool.machine_type
    disk_size_gb    = 150
    disk_type       = "pd-balanced"
    service_account = google_service_account.gke_node_sa.email

    oauth_scopes = [
      "https://www.googleapis.com/auth/logging.write",
      "https://www.googleapis.com/auth/monitoring",
      "https://www.googleapis.com/auth/devstorage.read_only"
    ]

    workload_metadata_config {
      mode = "GKE_METADATA"
    }

    shielded_instance_config {
      enable_secure_boot          = true
      enable_integrity_monitoring = true
    }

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
