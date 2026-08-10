# ggl-deployments-helm

Repository 2 of 3 in the Enterprise DevOps Architecture.

## Overview
This repository serves as the single source of truth for Helm Charts and per-service configuration values for the Enterprise Generative AI, Agentic AI & RAG Platform deployed on GKE.

---

## 🏗️ Core Helm Charts Architecture (`charts/`)

| Chart Directory | Chart Type | Workload Primitive | Purpose & Role |
| :--- | :--- | :--- | :--- |
| **`platform-base-library/`** | Library Chart (`v1.0.0`) | Reusable Templates | Shared base template library (`type: library`). Provides `_deployment.yaml-base.tpl`, `_statefulset.yaml-base.tpl`, HPA dual-metric scaling, NGINX Ingress, and helper templates. |
| **`standard-microservice-app/`** | App Chart (`v1.0.2`) | `kind: Deployment` | Used by standard AI microservices (`llm-gateway`, `prompt-orchestrator`). Extends `platform-base-library` with SSL init containers (PEM to PKCS8/JKS/P12), sidecars, and pod monitoring. |
| **`spark-statefulset-workload/`** | App Chart (`v2.0.1`) | `kind: StatefulSet` | Dedicated StatefulSet chart for master/worker Spark topologies (`embeddings-spark-indexer`) processing batch vector embeddings. |

### Role of Files Inside Each Chart Directory
- **`Chart.yaml`**: Mandatory Helm metadata file. Declares chart version, app version, description, and dependency links (`platform-base-library`). Required by the `helm` CLI engine.
- **`values.yaml`**: Baseline default fallback values when a chart is rendered without external overrides.
- **`templates/`**: Kubernetes manifest templates rendered by Helm.

---

## 📄 Central Values Architecture (`values/`)

Helm merges values files sequentially from left to right during Harness CD deployment:
$$\text{common\_values.yaml} \longrightarrow \text{deployment\_values.yaml} \longrightarrow \text{service-specific-values.yaml}$$

### 1. `common_values.yaml` (Platform-Wide Shared Defaults)
- Global platform configuration passed to **all** service deployments.
- Contains Kafka bootstrap brokers, Sentry DSNs, Vault endpoints, Cloud SQL `pgvector` host settings, and Guardrails safety flags.

### 2. `deployment_values.yaml` (Infrastructure & Scheduling Policies)
- Controls GKE node placement, Multi-AZ zone affinity (`us-central1-a`, `us-central1-b`), taints/tolerations, and NFS storage mounts.
- Managed by DevOps/SRE teams to separate infrastructure rules from application code.

### 3. Service-Specific Values Files
- **`llm-gateway-values.yaml`**: API Gateway configuration, rate-limiting, token metering, and HPA auto-scaling (5 to 30 replicas).
- **`prompt-orchestrator-values.yaml`**: Agentic AI workflow orchestrator, LangChain/LlamaIndex execution settings, and tool calling flags.
- **`embeddings-spark-values.yaml`**: Spark StatefulSet master/worker cluster configuration for batch vector embedding generation.
