# ggl-infra-terraform

Repository 1 of 3 in the Enterprise DevOps Architecture.

## Overview
This repository contains all Terraform Infrastructure as Code (IaC) modules and configurations for provisioning GCP and GKE platform dependencies.

## Structure
- `environments/`: Environment-specific Terraform variable files (`prod_gke.tfvars`, `staging_gke.tfvars`).
- `vault/`: HashiCorp Vault KV v2 secret engine module (`secret/data/ggl/prod/`).
- `gke_cluster/`: Parameterized GKE Cluster module (Baseline CPU pool, dedicated GPU pool for local LLMs, Spot pool for Spark StatefulSets, and NAP scale-to-zero) + `vault.tf`.
- `databases/`: Multi-instance Cloud SQL database architecture with dynamic runtime pipeline targeting (`TARGET_DB` = `all` | `transactional_db` | `vector_db` | `analytics_db`):
  - `transactional_db/`: REST microservice database instance (`max_connections = 500`, audit logging, `main.tf`, `variables.tf`, `outputs.tf`, `vault.tf` $\rightarrow$ `secret/data/ggl/prod/databases/transactional`).
  - `vector_db/`: Dedicated Cloud SQL instance with `pgvector` & HNSW indexing (`max_connections = 250`, `maintenance_work_mem = 1GB`, `shared_buffers = 4GB`, `main.tf`, `variables.tf`, `outputs.tf`, `vault.tf` $\rightarrow$ `secret/data/ggl/prod/databases/vector`).
  - `analytics_db/`: Telemetry & audit logging database instance (`max_connections = 150`, `main.tf`, `variables.tf`, `outputs.tf`, `vault.tf` $\rightarrow$ `secret/data/ggl/prod/databases/analytics`).
- `service_accounts/`: Dynamic, template-driven GCP Service Account (SA) & IAM role binding provisioning (`templates/*.yaml`) including `sa-devops-admin.yaml` + `vault.tf`.
- `namespace/`: Kubernetes Namespace provisioning (`prod-apps`), NGINX Ingress TLS secrets, dynamic Vault secret consumption reading directly from submodule Vault paths (`databases/transactional`, `databases/vector`, `databases/analytics`), GCS buckets, and private DNS zones.
- `workload_identity/`: GKE Workload Identity bindings connecting K8s Service Accounts (`k8s-sa-{service}`) to GCP SAs using `iam.gke.io/gcp-service-account` annotations + `vault.tf`.

## Execution Order (DR Sequence)
1. Prerequisites & Vault Population
2. Databases Pipeline (`databases/` with dynamic `TARGET_DB` selection)
3. GKE Cluster Pipeline (`gke_cluster/`)
4. Service Accounts Pipeline (Runs parallel with GKE)
5. Namespace Pipeline (Depends on GKE + DB outputs via direct Vault subpaths)
6. Workload Identity Pipeline (`workload_identity/`)
7. Migrations & Seeding Pipeline
