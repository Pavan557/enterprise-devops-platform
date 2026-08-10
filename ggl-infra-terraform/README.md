# ggl-infra-terraform

Repository 1 of 3 in the Enterprise DevOps Architecture.

## Overview
This repository contains all Terraform Infrastructure as Code (IaC) modules and configurations for provisioning GCP and GKE platform dependencies.

## Structure
- `environments/`: Environment-specific Terraform variable files (`prod_gke.tfvars`, `staging_gke.tfvars`).
- `gke_cluster/`: Parameterized GKE Cluster module (Baseline CPU pool, dedicated GPU pool for local LLMs, Spot pool for Spark StatefulSets, and NAP scale-to-zero).
- `databases/`: Cloud SQL multi-engine instance provisioning (`POSTGRES_15`) with `pgvector` extension and HNSW cosine index.
- `service_accounts/`: Dynamic, template-driven GCP Service Account (SA) & IAM role binding provisioning (`templates/*.yaml`).
- `namespace/`: Kubernetes Namespace provisioning (`prod-apps`), NGINX Ingress TLS secrets, central Vault secrets integration (~100+ keys structure), GCS buckets, and private DNS zones.
- `workload_identity/`: GKE Workload Identity bindings connecting K8s Service Accounts (`k8s-sa-{service}`) to GCP SAs using `iam.gke.io/gcp-service-account` annotations.

## Execution Order (DR Sequence)
1. Prerequisites & Vault Population
2. Databases Pipeline
3. GKE Cluster Pipeline
4. Service Accounts Pipeline (Runs parallel with GKE)
5. Namespace Pipeline (Depends on GKE + DB outputs)
6. Workload Identity Pipeline (`workload_identity/`)
7. Migrations & Seeding Pipeline
