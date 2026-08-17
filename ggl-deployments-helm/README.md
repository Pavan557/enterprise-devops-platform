# ggl-deployments-helm

Repository 2 of 3 in the Enterprise DevOps Architecture.

## Overview
This repository contains all **Helm v3 library charts, application charts, StatefulSet workload templates, and service-specific values files** for deploying GenAI microservices onto GKE.

---

## 🏛️ Helm Architecture & Chart Hierarchy

```
ggl-deployments-helm/
├── charts/
│   ├── platform-base-library/                    # Shared Base Library Chart (v1.0.0)
│   │   ├── Chart.yaml
│   │   └── templates/
│   │       ├── _helpers.tpl                      # Common naming & label helpers
│   │       ├── _deployment.yaml-base.tpl         # Base Deployment with Multi-AZ podAntiAffinity
│   │       ├── _statefulset.yaml-base.tpl        # Base StatefulSet with Multi-AZ podAntiAffinity
│   │       ├── _hpa.yaml-base.tpl                # Dual-Metric HPA with 300s scale-down stabilization
│   │       ├── _pdb.yaml-base.tpl                # Pod Disruption Budget template (minAvailable: 1)
│   │       ├── _ingress.yaml-base.tpl            # NGINX Ingress template
│   │       └── _service.yaml-base.tpl            # Service template
│   │
│   ├── standard-microservice-app/                # Deployment App Chart (v1.0.2)
│   │   ├── Chart.yaml
│   │   ├── values.yaml                           # Chart baseline fallbacks
│   │   └── templates/                            # Ingress, Service, HPA, PDB, SSL Init Container
│   │
│   └── spark-statefulset-workload/               # StatefulSet Spark Cluster Chart (v2.0.1)
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/                            # Master & Worker StatefulSets, Headless Service
│
└── values/                                       # Environment & Service Value Overrides
    ├── common_values.yaml                        # Global platform defaults (JFrog, Kafka, Vault, Sentry)
    ├── deployment_values.yaml                    # GKE Multi-AZ affinity, node selectors, NFS mounts
    ├── llm-gateway-values.yaml                   # Multi-LLM Fallback Hierarchy & Circuit Breakers
    ├── prompt-orchestrator-values.yaml           # LangChain + LangGraph Agentic Values
    ├── embeddings-spark-values.yaml              # Distributed Spark Vector Indexer Values
    ├── otel-collector-values.yaml                # OpenTelemetry Collector Sentry Exporter Values
    ├── langsmith-observability-values.yaml       # LangSmith GenAI LLM Tracing Values
    ├── nemo-guardrails-values.yaml               # NeMo Safety Guardrails Proxy Values
    ├── agent-tool-registry-values.yaml           # Model Context Protocol (MCP) Tool Server Values
    └── finance-agent-values.yaml                 # Sample Custom AI Agent Values
```

---

## 🛠️ High Availability (HA) & Production Hardening Features

1. **Multi-AZ Pod Anti-Affinity**: Configured across base templates (`_deployment.yaml-base.tpl`, `_statefulset.yaml-base.tpl`) using `topologyKey: "topology.kubernetes.io/zone"` to prevent single-zone outages.
2. **Dual-Metric HPA with Stabilization**: HPA scales on CPU (70%) and Memory (75%) utilization with `behavior.scaleDown.stabilizationWindowSeconds: 300` to eliminate metric flapping.
3. **Pod Disruption Budgets (PDBs)**: Configured with `minAvailable: 1` (`_pdb.yaml-base.tpl`) ensuring 100% availability during GKE cluster upgrades and node drains.
4. **Multi-LLM Circuit Breaker Hierarchy (`llm-gateway-values.yaml`)**:
   - OpenAI (`gpt-4o`) $\rightarrow$ Anthropic (`claude-3-5-sonnet`) $\rightarrow$ Google (`gemini-1.5-pro`) $\rightarrow$ Local GPU Pool (`vllm` running `llama-3.1-70b`).
   - Automatically trips circuit breakers on 3 consecutive `5xx` errors or timeouts (>5000ms).

---

## ⚙️ Helm Values Merging Sequence in Harness CD

Harness CD merges value files sequentially from left to right:
```bash
helm template release-name charts/standard-microservice-app \
  -f values/common_values.yaml \
  -f values/<service-name>-values.yaml \
  -f values/deployment_values.yaml
```
