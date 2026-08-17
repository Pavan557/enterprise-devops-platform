<div align="center">

# 🚀 Enterprise GenAI & Agentic DevOps Infrastructure Platform

### *Production-Grade 3-Repository Modular Architecture for Multi-LLM, RAG & Agentic AI Systems*

![GCP](https://img.shields.io/badge/GCP-4285F4?style=for-the-badge&logo=google-cloud&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform_1.5.7-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![Helm](https://img.shields.io/badge/Helm_v3-0F1689?style=for-the-badge&logo=helm&logoColor=white)
![Harness](https://img.shields.io/badge/Harness_IACM_--_CD-000000?style=for-the-badge&logo=harness&logoColor=white)
![HashiCorp Vault](https://img.shields.io/badge/HashiCorp_Vault-000000?style=for-the-badge&logo=vault&logoColor=white)
![Sentry](https://img.shields.io/badge/Sentry_APM-362D59?style=for-the-badge&logo=sentry&logoColor=white)
![OpenTelemetry](https://img.shields.io/badge/OpenTelemetry-000000?style=for-the-badge&logo=opentelemetry&logoColor=white)
![LangChain](https://img.shields.io/badge/LangChain_--_LangGraph-1C3C3C?style=for-the-badge&logo=langchain&logoColor=white)

---

</div>

## 🌟 Executive Overview

Welcome to the **Enterprise GenAI & Agentic DevOps Platform**. This repository contains a battle-tested, Fortune-500 standard **3-Repository Architecture** engineered to provision, deploy, and scale complex **Generative AI, Agentic AI, RAG, and Multi-LLM Workloads** on Google Kubernetes Engine (GKE).

Designed with strict separation of concerns, Zero-Trust security governance (HashiCorp Vault KV v2 secret wiring), granular multi-instance database topology with dynamic pipeline selection (`TARGET_DB`), keyless GCP OIDC authentication (`.harness/connectors/`), multi-AZ resilience (`podAntiAffinity` + PDBs), and extreme cloud cost optimization, this platform provides out-of-the-box infrastructure for deploying enterprise AI agents in under **5 minutes**.

---

## 🏛️ System Architecture

```
                                      ┌────────────────────────────────────────────────────────┐
                                      │            NGINX Ingress / TLS Gateway                 │
                                      └───────────────────────────┬────────────────────────────┘
                                                                  │
                        ┌─────────────────────────────────────────┼────────────────────────────────────────┐
                        │                                         │                                        │
                        ▼                                         ▼                                        ▼
        ┌───────────────────────────────┐         ┌───────────────────────────────┐        ┌───────────────────────────────┐
        │        Security Layer         │         │     GenAI & Agentic Core      │        │     Observability Stack       │
        ├───────────────────────────────┤         ├───────────────────────────────┤        ├───────────────────────────────┤
        │ • Safety Guardrails Proxy     │ ──────► │ • AI Gateway & Token Metering │ ─────► │ • OpenTelemetry Collector     │
        │ • Vault Key Auto-Rotation     │         │ • Agentic Prompt Orchestrator │        │   └─► Sentry Error Exporter   │
        │ • OPA Policy Guardrails       │         │ • RAG Vector Ingestion Engine │        │   └─► Prometheus Metrics      │
        └───────────────────────────────┘         │ • Spark Vector Indexer Cluster│        │ • LangSmith LLM Tracing       │
                                                  └───────────────┬───────────────┘        └───────────────────────────────┘
                                                                  │
                                                  ┌───────────────┴───────────────┐
                                                  │     High-Speed Data Layer     │
                                                  ├───────────────────────────────┤
                                                  │ • Redis Semantic Response Cache│
                                                  │ • Kafka Event Streaming Bus   │
                                                  │ • Model Context Protocol (MCP)│
                                                  └───────────────────────────────┘
```

---

## 📦 3-Repository Modular Design

```
enterprise-devops-platform/
├── ggl-infra-terraform/                          # Repo 1: Infrastructure & Cloud Provisioning
│   ├── environments/                             # Environment tfvars (prod_gke.tfvars, staging_gke.tfvars)
│   ├── vault/                                    # HashiCorp Vault KV v2 Secret Engine Module
│   ├── gke_cluster/                              # Parameterized GKE Module + vault.tf
│   ├── databases/                                # Multi-Instance Database Architecture
│   │   ├── main.tf                               # Wrapper for TARGET_DB = all
│   │   ├── transactional_db/                     # Cloud SQL REST Database Submodule + vault.tf
│   │   ├── vector_db/                            # Cloud SQL pgvector Database Submodule + vault.tf
│   │   └── analytics_db/                         # Cloud SQL Analytics Database Submodule + vault.tf
│   ├── service_accounts/                         # Dynamic YAML Template Engine (sa-devops-admin) + vault.tf
│   ├── namespace/                                # K8s Namespace & Direct Submodule Vault Secret Reader
│   └── workload_identity/                        # GKE Workload Identity Bindings + vault.tf
│
├── ggl-deployments-helm/                         # Repo 2: Helm Charts & Values Repository
│   ├── charts/
│   │   ├── platform-base-library/                # Shared Base Library Chart (v1.0.0 with PodAntiAffinity & PDBs)
│   │   ├── standard-microservice-app/            # Deployment Application Chart (v1.0.2)
│   │   └── spark-statefulset-workload/           # StatefulSet Spark Embedding Cluster Chart (v2.0.1)
│   └── values/
│       ├── common_values.yaml                    # Global Platform Defaults (JFrog, Kafka, Sentry, Vault)
│       ├── deployment_values.yaml                # GKE Multi-AZ Affinity, Node Selectors, NFS
│       ├── llm-gateway-values.yaml               # Multi-LLM Circuit Breaker & Fallback Chain
│       ├── prompt-orchestrator-values.yaml       # LangChain + LangGraph Agentic Values
│       ├── embeddings-spark-values.yaml          # Distributed Spark Vector Indexer Values
│       └── finance-agent-values.yaml             # Sample Custom Agent Values
│
└── ggl-pipelines-cicd/                           # Repo 3: CI/CD & Security Pipelines
    ├── .harness/                                 # Harness Connector-as-Code Directory
    │   └── connectors/                           # Declarative OIDC Connectors (gcp_prod & gcp_staging)
    ├── harness/
    │   ├── services/                             # Harness CD Service Definitions (9 Microservices)
    │   ├── stages/                               # Universal 3-Stage IACM Building Blocks (Dynamic TARGET_DB Pathing)
    │   ├── pipelines/                            # DR Sequence Pipelines (01 through 07)
    │   └── opa-policies/                         # OPA Rego Workload Identity Security Guardrails
```

---

## 🔥 Key Enterprise Innovations & Hardening

### 1. Keyless GCP OIDC Authentication & Connector-as-Code (`.harness/connectors/`)
- **Keyless Authentication**: Pipelines authenticate to GCP via **OIDC Workload Identity Federation** impersonating `sa-devops-admin@<project_id>.iam.gserviceaccount.com`.
- **Connector-as-Code**: OIDC connectors are version-controlled in `.harness/connectors/gcp_prod_oidc_connector.yaml` and `gcp_staging_oidc_connector.yaml`.

### 2. Dynamic Database Pipeline Selection & Submodule Vault Isolation
- **Granular Pipeline Execution (`TARGET_DB`)**: Harness IACM pipeline introduces `TARGET_DB` (`all`, `transactional_db`, `vector_db`, `analytics_db`) allowing DevOps engineers to target individual database modules dynamically.
- **Direct Submodule Vault Secret Isolation**: `transactional_db/vault.tf`, `vector_db/vault.tf`, and `analytics_db/vault.tf` write directly to dedicated Vault paths (`secret/data/ggl/prod/databases/<submodule>`). `namespace/vault.tf` reads directly from these isolated subpaths, eliminating middleman aggregators.

### 3. Standalone Multi-Instance Database Topology (`databases/`)
- **Workload Isolation & Engine Tuning**:
  - `transactional_db/`: Cloud SQL PostgreSQL (`e2-standard-4`) tuned with `max_connections = 500` and audit logging.
  - `vector_db/`: Dedicated Cloud SQL instance (`db-custom-4-16384`) tuned with `max_connections = 250`, **`maintenance_work_mem = 1GB`** (for ultra-fast HNSW index builds), and **`shared_buffers = 4GB`**.
  - `analytics_db/`: Cloud SQL instance (`db-custom-8-32768`) tuned with `max_connections = 150` for heavy reporting queries.

### 4. High Availability (HA) & Resiliency (`ggl-deployments-helm`)
- **Multi-AZ `podAntiAffinity`**: Schedules replicas across distinct availability zones (`topology.kubernetes.io/zone`) to prevent single-zone cloud outages.
- **Dual-Metric HPA & Stabilization**: HPA scales on CPU (70%) & Memory (75%) utilization with a 300s scale-down stabilization window to eliminate metric flapping.
- **Pod Disruption Budgets (PDBs)**: Configured with `minAvailable: 1` (`_pdb.yaml-base.tpl`) to guarantee zero downtime during GKE cluster maintenance.

---

## ⚡ Standardized Harness IACM Workspace Naming

Pattern: **`<environment-name>_<resource-name>_<target-workload>_workspace`**

| Pipeline File | Target Component Path | Production Workspace (`ENV = prod`) | Staging Workspace (`ENV = staging`) |
| :--- | :--- | :--- | :--- |
| **`01-databases-pipeline` (`TARGET_DB = all`)** | `databases` | `prod_databases_all_workspace` | `staging_databases_all_workspace` |
| **`01-databases-pipeline` (`TARGET_DB = vector_db`)** | `databases/vector_db` | `prod_databases_vector_db_workspace` | `staging_databases_vector_db_workspace` |
| **`02-gke-cluster-pipeline`** | `gke_cluster` | `prod_gke-cluster_all_workspace` | `staging_gke-cluster_all_workspace` |
| **`03-service-accounts-pipeline`** | `service_accounts` | `prod_service-accounts_all_workspace` | `staging_service-accounts_all_workspace` |
| **`04-namespace-pipeline`** | `namespace` | `prod_namespace_all_workspace` | `staging_namespace_all_workspace` |
| **`05-pods-workload-identity-pipeline`** | `workload_identity` | `prod_pods-workload-identity_all_workspace` | `staging_pods-workload-identity_all_workspace` |

---

<div align="center">

### 💡 Phase 1.5 Hardened & Keyless OIDC Pipeline Architecture Complete

*Engineered with ❤️ for Next-Gen Enterprise AI Engineering*

</div>
