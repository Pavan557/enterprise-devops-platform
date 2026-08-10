terraform {
  required_version = ">= 1.5.7"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
  }
}

# 1. Provision Kubernetes Service Account (KSA) for each service with GCP SA annotation
resource "kubernetes_service_account" "ksas" {
  for_each = toset(var.services)

  metadata {
    name      = "k8s-sa-${each.key}"
    namespace = var.namespace
    annotations = {
      "iam.gke.io/gcp-service-account" = "sa-${each.key}@${var.project_id}.iam.gserviceaccount.com"
    }
    labels = {
      "app.kubernetes.io/name"       = each.key
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}

# 2. Grant Workload Identity User role binding on GCP SA for KSA
resource "google_service_account_iam_member" "workload_identity_bindings" {
  for_each = toset(var.services)

  service_account_id = "projects/${var.project_id}/serviceAccounts/sa-${each.key}@${var.project_id}.iam.gserviceaccount.com"
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[${var.namespace}/k8s-sa-${each.key}]"

  depends_on = [kubernetes_service_account.ksas]
}
