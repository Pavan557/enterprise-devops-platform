# ggl-pipelines-cicd

Repository 3 of 3 in the Enterprise DevOps Architecture.

## Overview
This repository manages all **Harness IACM (Infrastructure-as-Code Management)** and **Harness CD (Continuous Deployment)** pipeline orchestrations, stages, services, declarative connectors, and Open Policy Agent (OPA) security guardrails.

---

## 🏛️ Pipeline Authentication Architecture & Flow (Keyless OIDC)

All Harness pipelines authenticate to GCP using **OIDC Keyless Workload Identity Federation** via declarative Harness Connectors defined in `.harness/connectors/`.

```
┌───────────────────────────┐         ┌───────────────────────────┐         ┌───────────────────────────┐
│     Harness Pipeline      │         │   Harness OIDC Connector  │         │    GCP Cloud Platform     │
├───────────────────────────┤         ├───────────────────────────┤         ├───────────────────────────┤
│ Stage 2: Manage Workspace │ ──────► │ .harness/connectors/      │ ──────► │ GCP Workload Identity     │
│ Ref: gcp_<env>_oidc_conn  │         │ gcp_<env>_oidc_connector  │         │ Pool validates JWT Token  │
└─────────────┬─────────────┘         └───────────────────────────┘         └─────────────┬─────────────┘
              │                                                                           │
              ▼                                                                           ▼
┌───────────────────────────┐                                               ┌───────────────────────────┐
│ Stage 3: IACM Execution   │ ────────────────────────────────────────────► │ Impersonates sa-devops-   │
│ Runs Terraform Commands   │                                               │ admin for 60-min TTL      │
└───────────────────────────┘                                               └───────────────────────────┘
```

---

## 📁 Repository Structure

```
ggl-pipelines-cicd/
├── README.md                                     # Pipeline Architecture & Connector Docs
├── .harness/                                     # Harness Connector-as-Code Directory
│   └── connectors/                               # Declarative OIDC Connectors
│       ├── gcp_prod_oidc_connector.yaml          # Production OIDC Connector (sa-devops-admin@ggl-devops-prod)
│       └── gcp_staging_oidc_connector.yaml       # Staging OIDC Connector (sa-devops-admin@ggl-devops-staging)
├── harness/
│   ├── services/                                 # Harness CD Service Definitions (9 Microservices)
│   ├── stages/                                   # Universal 3-Stage IACM Building Blocks
│   │   ├── 01-pre-setup-vault.yaml               # Vault token & runtime secret verification
│   │   ├── 02-manage-iacm-workspace.yaml         # Connector: account.gcp_<ENV>_oidc_connector
│   │   └── 03-tf-execution.yaml                  # TF init, plan, OPA policy scan, apply
│   ├── pipelines/                                # DR Sequence Pipelines (01 through 07)
│   └── opa-policies/                             # Rego Security Policy (Workload Identity)
```

---

## ⚙️ Standardized Pipeline Design

### 1. Reusable Stage Building Blocks (`harness/stages/`)
- **`01-pre-setup-vault.yaml`**: Verifies Vault token readiness for application runtime secrets.
- **`02-manage-iacm-workspace.yaml`**: Dynamic pathing: `path: "ggl-infra-terraform/databases/<TARGET_DB>"` and `connectorRef: "account.gcp_<ENV>_oidc_connector"`.
- **`03-tf-execution.yaml`**: Executes Terraform actions (`plan`, `apply`, `destroy`) with OPA policy scanning.

### 2. Standardized Workspace Naming Convention
Pattern: **`<environment-name>_<resource-name>_<target-workload>_workspace`**
- Example: `prod_databases_vector_db_workspace`
- Example: `prod_gke-cluster_all_workspace`

### 3. Security & Governance (`harness/opa-policies/`)
- **`enforce_workload_identity.rego`**: Evaluates Terraform plans before `terraform apply`, enforcing strict GKE Workload Identity bindings.

---

## 🚀 Execution Order (Disaster Recovery Sequence)

```
01-databases-pipeline ────► 02-gke-cluster-pipeline ────► 03-service-accounts-pipeline ──┐
                                                                                         │
06-migrations-pipeline ◄─── 05-pods-workload-identity ◄─── 04-namespace-pipeline ◄───────┘
          │
          ▼
07-cd-pods-deployment (Helm Microservice Release)
```
