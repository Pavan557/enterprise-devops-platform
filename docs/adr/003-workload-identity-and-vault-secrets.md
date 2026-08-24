# ADR 003: Workload Identity & HashiCorp Vault Zero-Trust Secret Management

* **Status**: Accepted
* **Date**: 2026-08-24
* **Authors**: Security & Platform Architecture Team

## Context & Problem Statement
Storing static Google Cloud Service Account JSON keys in application pods or committing passwords into Git repositories poses severe security risks. We needed a Zero-Trust secret management architecture where microservices consume cloud resources without static credentials.

## Decision Drivers
* **Zero Static Keys in Pod Memory**: Pods must authenticate to GCP services (Cloud Storage, Cloud SQL, BigQuery) without embedding Service Account JSON keys.
* **Dynamic Secret Provisioning**: Terraform modules must write dynamic outputs (DB passwords, SA emails, API keys) directly to HashiCorp Vault KV v2 secret paths.
* **Principle of Least Privilege**: Kubernetes Service Accounts (KSAs) must map 1-to-1 with GCP Service Accounts (GSAs).

## Decision Outcome
Chosen Solution: **GKE Workload Identity + HashiCorp Vault KV v2 Integration**.

### Architecture Mechanics
1. **GKE Workload Identity**: K8s Service Accounts (`k8s-sa-{service}`) are annotated with `iam.gke.io/gcp-service-account = sa-{service}@project.iam.gserviceaccount.com`. GKE automatically exchanges K8s service account tokens for short-lived GCP OAuth2 access tokens via `GKE_METADATA`.
2. **HashiCorp Vault KV v2**: Infrastructure submodules (`transactional_db/`, `vector_db/`, `gke_cluster/`) write secrets directly to `secret/data/ggl/<env>/<component>`. Downstream Kubernetes namespaces read these paths to populate `central-vault-secrets`.

### Positive Consequences
* **Complete Key Elimination**: Zero static JSON keys exist in application deployments.
* **Audit Trail**: Every secret access is logged in HashiCorp Vault audit logs.
