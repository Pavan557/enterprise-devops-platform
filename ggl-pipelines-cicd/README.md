# ggl-pipelines-cicd

Repository 3 of 3 in the Enterprise DevOps Architecture.

## Overview
This repository contains all pipeline configurations, Harness Service Definitions, building block stages, and OPA security governance policies for Harness IACM and Harness CD deployments.

---

## ⚙️ Harness Service Definitions (`harness/services/`)

Each service in Harness CD links a specific Helm chart with its corresponding value files:

| Harness Service Name | Target Helm Chart (`charts/`) | Values File Merging Order | Workload Type |
| :--- | :--- | :--- | :--- |
| **`llm-gateway-service`** | `charts/standard-microservice-app` | `common_values.yaml` $\rightarrow$ `llm-gateway-values.yaml` $\rightarrow$ `deployment_values.yaml` | Deployment |
| **`prompt-orchestrator-service`** | `charts/standard-microservice-app` | `common_values.yaml` $\rightarrow$ `prompt-orchestrator-values.yaml` $\rightarrow$ `deployment_values.yaml` | Deployment |
| **`embeddings-spark-service`** | `charts/spark-statefulset-workload` | `common_values.yaml` $\rightarrow$ `embeddings-spark-values.yaml` $\rightarrow$ `deployment_values.yaml` | StatefulSet |

---

## 🔒 Automated Security Governance (OPA Policies)
Security is integrated as a core requirement across all IACM pipelines:
- `harness/opa-policies/enforce_workload_identity.rego`: Rego policy automatically scanned during `03-tf-execution.yaml` step (`init` -> `plan` -> **`OPA Scan`** -> `apply`).
- **Policy Enforcement**: Ensures no Kubernetes Service Account is deployed without explicit GKE Workload Identity bindings (`iam.gke.io/gcp-service-account`). Non-compliant plans are automatically blocked before `apply`.

---

## 🚀 Universal 3-Stage IACM Architecture
All infrastructure pipelines enforce a standardized 3-stage execution flow:
1. **Stage 1 (Pre-Setup)**: Authenticates to Vault via AppRole and resolves environment-specific `cluster_id_v`.
2. **Stage 2 (Manage IACM Workspace)**: Dynamically creates/configures the Harness IACM workspace with Terraform 1.5.7, Git repository paths, OIDC GCP connectors, and `tfvars`.
3. **Stage 3 (TF Execution)**: Runs `init` -> `plan` -> **`OPA Policy Scan`** -> `apply` (conditional on `TF_ACTION == "apply"`).

---

## 📦 Disaster Recovery (DR) Pipeline Order
1. `01-databases-pipeline.yaml`
2. `02-gke-cluster-pipeline.yaml`
3. `03-service-accounts-pipeline.yaml`
4. `04-namespace-pipeline.yaml`
5. `05-pods-workload-identity-pipeline.yaml`
6. `06-migrations-pipeline.yaml`
7. `07-cd-pods-deployment.yaml`
