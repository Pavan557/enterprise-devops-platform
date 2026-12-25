<div align="center">

# 🚀 Enterprise GenAI & Microservices Infrastructure Platform

### *Enterprise-Grade Reference Architecture for AI & Microservices Infrastructure*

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

## 🌟 Architectural Overview

This repository serves as an **Enterprise-Grade Reference Architecture** for provisioning, deploying, and scaling complex **Generative AI, Agentic RAG, and Microservices workloads** on Google Kubernetes Engine (GKE).

Functioning as a unified specification monorepo, it houses three decoupled lifecycle domains:
1. **`ggl-infra-terraform`**: Infrastructure-as-Code for GCP, GKE, Cloud SQL, Vault secret wiring, and GKE Workload Identity.
2. **`ggl-deployments-helm`**: Helm v3 base library charts, microservice deployment specs, and StatefulSet workloads enforcing Kubernetes Restricted Pod Security Standards.
3. **`ggl-pipelines-cicd`**: Harness IACM/CD declarative pipelines, stage building blocks, OIDC keyless connectors, and OPA security policy governance.

---

## 🏛️ System Topology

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

## 📦 3-Repository Domain Structure & Governance

```
enterprise-devops-platform/
├── .github/                                      # GitHub Actions CI & Governance Controls
│   ├── CODEOWNERS
│   ├── SECURITY.md
│   ├── pull_request_template.md
│   └── workflows/
│       └── lint-and-validate.yml                 # Automated Terraform fmt, Helm lint & OPA CI
│
├── docs/                                         # Architecture Design & Decision Records (ADRs)
│   ├── architecture/
│   │   └── enterprise-devops-platform-architecture.md
│   └── adr/
│       ├── 001-decoupled-domain-monorepo.md
│       ├── 002-harness-iacm-over-direct-ci.md
│       ├── 003-workload-identity-and-vault-secrets.md
│       └── 004-multi-database-cloudsql-isolation.md
│
├── ggl-infra-terraform/                          # Domain 1: Infrastructure & Cloud Provisioning
│   ├── environments/                             # Environment tfvars (prod_gke.tfvars, staging_gke.tfvars)
│   ├── vault/                                    # HashiCorp Vault KV v2 Secret Engine Module
│   ├── gke_cluster/                              # Hardened GKE Module (Custom Node SA, Shielded VMs, GKE_METADATA)
│   ├── databases/                                # Multi-Instance Database Topology (REST, pgvector, Analytics)
│   ├── service_accounts/                         # Dynamic GCP SA Engine (sa-devops-admin) + vault.tf
│   ├── namespace/                                # K8s Namespace & Direct Submodule Vault Secret Reader
│   └── workload_identity/                        # GKE Workload Identity Bindings + vault.tf
│
├── ggl-deployments-helm/                         # Domain 2: Helm Charts & Values Specifications
│   ├── charts/
│   │   ├── platform-base-library/                # Shared Base Library Chart (Restricted SecurityContext & TopologySpread)
│   │   ├── standard-microservice-app/            # Deployment App Chart + Decoupled K8s DDL Migration Job
│   │   └── spark-statefulset-workload/           # StatefulSet Spark Embedding Cluster Chart (v2.0.1)
│   └── values/                                   # Service values overrides (replicaCount >= 2, PDB enabled)
│
└── ggl-pipelines-cicd/                           # Domain 3: CI/CD & Policy Governance
    └── .harness/                                 # Central Harness GitOps Root
        ├── connectors/                           # Declarative OIDC Connectors (gcp_prod & gcp_staging)
        ├── stages/                               # Universal 3-Stage IACM Building Blocks
        ├── services/                             # Harness CD Service Definitions (9 Microservices)
        ├── pipelines/                            # DR Sequence Pipelines (01 through 07)
        └── opa-policies/                         # Rego Policy Pack (deny_public_ip, deletion_protection, WI)
```

---

## 🔒 Senior Architect Security & Hardening Highlights

### 1. GKE Node Security & Metadata Concealment
- **Dedicated Node Service Account**: Replaced default Compute SA with `google_service_account.gke_node_sa` carrying minimal roles (`logging.logWriter`, `monitoring.metricWriter`, `stackdriver.resourceMetadata.writer`).
- **Scope Restriction**: Removed broad `cloud-platform` OAuth scope.
- **Shielded VM & Metadata**: Enforced `enable_secure_boot = true`, `enable_integrity_monitoring = true`, and `workload_metadata_config { mode = "GKE_METADATA" }` to conceal Compute Engine metadata.

### 2. Kubernetes Workload Security (Restricted Profile)
- **Pod SecurityContext**: Enforced `runAsNonRoot: true`, `runAsUser: 10001`, `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true`, and `capabilities: drop: ["ALL"]`.
- **Availability Zone Distribution**: Replaced soft anti-affinity with hard `topologySpreadConstraints` across zones (`maxSkew: 1`, `whenUnsatisfiable: DoNotSchedule`).

### 3. Decoupled Database DDL Schema Migrations
- **Separation of Concerns**: Removed bash `local-exec` DDL hooks from Terraform. Migrations are executed via a dedicated Kubernetes `Job` template (`db-migration-job.yaml`) using short-lived credentials.

### 4. Policy-as-Code & CI Governance
- **Multi-File OPA Policy Pack**: Evaluates `deny_public_ip.rego`, `enforce_deletion_protection.rego`, and `enforce_workload_identity.rego` pre-apply.
- **GitHub Actions CI**: `.github/workflows/lint-and-validate.yml` runs `terraform fmt -check`, `helm lint`, and OPA policy checks on all Pull Requests.

---

## 📚 Architecture Design & Decision Records (ADRs)

### Target Platform Architecture
- 📄 [Enterprise DevOps Platform — Architecture Design](docs/architecture/enterprise-devops-platform-architecture.md)

### Architecture Decision Records (ADRs)
Detailed technical decision logs are documented in `docs/adr/`:
- 📄 [001: Decoupled Domain Monorepo Architecture](file:///Users/pavan/Desktop/devops/docs/adr/001-decoupled-domain-monorepo.md)
- 📄 [002: Harness IACM & Policy Governance over Direct CI](file:///Users/pavan/Desktop/devops/docs/adr/002-harness-iacm-over-direct-ci.md)
- 📄 [003: Workload Identity & Vault Secret Management](file:///Users/pavan/Desktop/devops/docs/adr/003-workload-identity-and-vault-secrets.md)
- 📄 [004: Multi-Instance Cloud SQL Workload Isolation](file:///Users/pavan/Desktop/devops/docs/adr/004-multi-database-cloudsql-isolation.md)

---

## 🔄 End-to-End Request & Traffic Flow

```mermaid
flowchart TB
    subgraph EDGE["External Traffic & Ingress"]
        direction LR
        USER(["End User / Client"])
        DNS["Cloud DNS<br/>app-a-dev.company.com"]
        LB["GCP External / Internal<br/>Application Load Balancer"]
        ING["GKE NGINX Ingress Controller<br/>Host + URL Path Routing"]

        USER --> DNS
        DNS -->|"Resolves to LB IP"| LB
        LB <-->|"Request / Response"| ING
        USER <-.->|"Response via LB"| LB
    end

    subgraph SECURITY["Secrets and Identity"]
        direction TB
        VAULT["HashiCorp Vault"]
        WI["GKE Workload Identity"]
        IAM["GCP IAM / Service Accounts"]

        WI --> IAM
    end

    subgraph GKE["GKE Cluster - Development"]
        direction TB

        subgraph NS["Namespace: app-a-dev"]
            direction TB
            NGINX["NGINX Routing Rules"]
            K8S_CFG["K8s Secrets and ConfigMaps<br/>(DB Credentials / JSON Config)"]

            subgraph SVCS["Kubernetes Services"]
                direction LR
                SVC1["frontend-service"]
                SVC2["backend-service"]
                SVC3["worker-service"]
            end

            FE["Frontend Pods"]
            BE["Backend API Pods"]
            WK["Worker Pods"]

            NGINX --> SVC1
            NGINX --> SVC2
            NGINX --> SVC3

            SVC1 --> FE
            SVC2 --> BE
            SVC3 --> WK
            FE --> BE

            K8S_CFG -.->|"Helm mount"| FE
            K8S_CFG -.->|"Helm mount"| BE
            K8S_CFG -.->|"Helm mount"| WK
        end

        subgraph DATA["Application Data Services"]
            direction LR
            MYSQL[("MySQL")]
            PG[("PostgreSQL")]
            REDIS[("Redis Cache")]
            KAFKA[("Kafka / Messaging")]
        end

        BE --> MYSQL
        BE --> PG
        BE --> REDIS
        BE --> KAFKA
        WK --> PG
        WK --> KAFKA
    end

    subgraph OBS["Observability - Cross-Cutting"]
        direction TB
        OTEL["OpenTelemetry Collector"]
        LOG["Logs / Metrics / Traces"]
        PROM["Prometheus / Grafana"]
        SENTRY["Sentry"]
        ALERT["Alerting / Incident Management"]

        OTEL --> LOG
        LOG --> PROM
        LOG --> SENTRY
        PROM --> ALERT
        SENTRY --> ALERT
    end

    EDGE <-->|"HTTP Request / Response"| GKE
    SECURITY -.->|"Vault mounted into namespace<br/>K8s Secrets and ConfigMaps<br/>WI tokens: BE, WK · GCP APIs: BE"| GKE
    GKE -.->|"Logs, Metrics and Traces<br/>(Ingress, Pods and Data Services)"| OBS
```

---

<div align="center">

### 💡 Enterprise Platform Architecture Complete

*Engineered with ❤️ for Next-Gen Enterprise AI & Microservices Platform Engineering*

</div>
