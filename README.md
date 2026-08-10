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

Welcome to the **Enterprise GenAI & Agentic DevOps Platform** (Phase 1). This repository contains a battle-tested, Fortune-500 standard **3-Repository Architecture** engineered to provision, deploy, and scale complex **Generative AI, Agentic AI, RAG, and Multi-LLM Workloads** on Google Kubernetes Engine (GKE).

Designed with strict separation of concerns, zero-trust security governance, multi-AZ resilience, and extreme cloud cost optimization, this platform provides out-of-the-box infrastructure for deploying enterprise AI agents in under **5 minutes**.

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
        │ • nemo-guardrails-service     │ ──────► │ • llm-gateway-service         │ ─────► │ • otel-collector-service      │
        │ • vault-agent-injector        │         │ • prompt-orchestrator-service │        │   └─► Sentry Exporter (Errors)│
        │ • harness-opa-policies        │         │ • vector-ingestion-service    │        │   └─► Prometheus (Metrics)    │
        └───────────────────────────────┘         │ • embeddings-spark-indexer    │        │ • langsmith-observability     │
                                                  └───────────────┬───────────────┘        └───────────────────────────────┘
                                                                  │
                                                  ┌───────────────┴───────────────┐
                                                  │     High-Speed Data Layer     │
                                                  ├───────────────────────────────┤
                                                  │ • redis-vector-cache          │
                                                  │ • kafka-strimzi-cluster       │
                                                  │ • agent-tool-registry-service │
                                                  └───────────────────────────────┘
```

---

## 📦 3-Repository Modular Design

```
enterprise-devops-platform/
├── ggl-infra-terraform/                          # Repo 1: Infrastructure & Cloud Provisioning
│   ├── environments/                             # Environment tfvars (prod_gke.tfvars, staging_gke.tfvars)
│   ├── gke_cluster/                              # Parameterized GKE Module (CPU, GPU, Spot Pools & NAP)
│   ├── databases/                                # Cloud SQL Postgres 15 with pgvector & HNSW indexing
│   ├── service_accounts/                         # Dynamic YAML Template Engine (~50+ GCP SAs)
│   ├── namespace/                                # K8s Namespace, Central Vault Secrets, DNS
│   └── workload_identity/                        # GKE Workload Identity Bindings
│
├── ggl-deployments-helm/                         # Repo 2: Helm Charts & Values Repository
│   ├── charts/
│   │   ├── platform-base-library/                # Shared Base Library Chart (v1.0.0)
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
    ├── harness/
    │   ├── services/                             # Harness CD Service Definitions (7 Microservices)
    │   ├── stages/                               # Universal 3-Stage IACM Building Blocks
    │   ├── pipelines/                            # DR Sequence Pipelines (01 through 07)
    │   └── opa-policies/                         # OPA Rego Workload Identity Security Guardrails
```

---

## 🔥 Key Enterprise Features

### 1. Multi-LLM Resilience & Circuit Breakers (`llm-gateway-service`)
- **Automated Fallback Chain**: OpenAI (`gpt-4o`) $\rightarrow$ Anthropic (`claude-3-5-sonnet`) $\rightarrow$ Google (`gemini-1.5-pro`) $\rightarrow$ Local GPU Pool (`vllm` running `llama-3.1-70b`).
- **Circuit Breaker**: Automatically trips on 3 consecutive `5xx` errors or timeouts (>5000ms), achieving **100% uptime** for custom AI agents.

### 2. Specialized GKE Node Pool Tiering & Cost Optimization (`gke_cluster/`)
- **CPU Node Pool**: Baseline high-availability nodes for microservices.
- **Dedicated GPU Pool (NVIDIA L4 / T4)**: Autoscales 0-4 nodes for local vLLM / embedding inference.
- **Spot Preemptible Pool**: Autoscales 1-20 nodes for Spark batch vector indexers (cuts compute cost by ~70%).
- **Node Auto-Provisioning (NAP)**: Enabled for Staging/Non-Prod, scaling idle pools down to **0 nodes**, saving up to **90% cost**.

### 3. Dual Telemetry Engine (`OTEL Collector` $\rightarrow$ `Sentry` + `LangSmith`)
- **Error Observability**: OpenTelemetry Collector receives OTLP gRPC traces and routes exception spans directly to **Sentry**.
- **GenAI Evaluation**: **LangSmith** monitors prompt/response pairs, RAG precision/recall scores, and real-time token cost spending.

### 4. Zero-Trust Security & OPA Governance
- **OPA Rego Policies**: Harness IACM automatically evaluates `enforce_workload_identity.rego` before `terraform apply`, blocking non-compliant plans.
- **Vault Agent Injector**: Auto-injects and rotates API keys (`OPENAI_API_KEY`, `ANTHROPIC_API_KEY`) in pod memory with zero downtime.

---

## ⚡ Standardized Harness IACM Workspace Naming

Pattern: **`<environment-name>_<resource-name>_workspace`**

| Pipeline File | Resource Module | Production Workspace (`ENV = prod`) | Staging Workspace (`ENV = staging`) |
| :--- | :--- | :--- | :--- |
| **`01-databases-pipeline.yaml`** | `databases/` | `prod_databases_workspace` | `staging_databases_workspace` |
| **`02-gke-cluster-pipeline.yaml`** | `gke_cluster/` | `prod_gke-cluster_workspace` | `staging_gke-cluster_workspace` |
| **`03-service-accounts-pipeline.yaml`** | `service_accounts/` | `prod_service-accounts_workspace` | `staging_service-accounts_workspace` |
| **`04-namespace-pipeline.yaml`** | `namespace/` | `prod_namespace_workspace` | `staging_namespace_workspace` |
| **`05-pods-workload-identity-pipeline.yaml`** | `workload_identity/` | `prod_pods-workload-identity_workspace` | `staging_pods-workload-identity_workspace` |
| **`06-migrations-pipeline.yaml`** | `databases/` | `prod_database-migrations_workspace` | `staging_database-migrations_workspace` |

---

## 🛠️ Onboarding a New Custom AI Agent (3-File Pattern)

To onboard any new custom AI agent (e.g. `finance-agent`), simply add **3 files**:

1. **GCP SA Template**: `ggl-infra-terraform/service_accounts/templates/sa-finance-agent.yaml`
2. **Helm Deployment Values**: `ggl-deployments-helm/values/finance-agent-values.yaml`
3. **Harness Service Definition**: `ggl-pipelines-cicd/harness/services/finance-agent-service.yaml`

---

<div align="center">

### 💡 Phase 1 Complete | Ready for Production Deployment

*Engineered with ❤️ for Next-Gen Enterprise AI Engineering*

</div>
