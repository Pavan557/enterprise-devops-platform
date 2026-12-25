# Enterprise DevOps Platform — Architecture Design

**Status:** Proposed reference architecture  
**Cloud:** Google Cloud Platform (GCP)  
**Container platform:** Google Kubernetes Engine (GKE)  
**Infrastructure:** Terraform  
**Application packaging:** Helm  
**CI/CD:** Centralized CI and Harness CD/IACM  
**Secrets:** HashiCorp Vault  
**Observability:** OpenTelemetry with centralized monitoring and alerting

---

## 1. Purpose and design principles

This document describes the target architecture for a centrally governed platform that allows application teams to build and deploy their own applications while the central DevOps/platform team owns infrastructure, environment provisioning, shared platform standards, and deployment enablement.

The key design principle is:

> **One application deployment namespace contains the complete application stack and has its own dedicated NGINX Ingress Controller and its own dedicated GCP Load Balancer frontend IP.**

A namespace is not created per microservice. All services that make up one application deployment are deployed together in that namespace.

### Core principles

- Central DevOps owns cloud infrastructure, GKE clusters, namespace onboarding, platform components, policy, and reusable deployment patterns.
- Application teams own their application source code and application-level changes.
- Application source code is stored in separate repositories, not in the central platform repository.
- The central CI/CD system connects to each application repository to build and deploy its artifacts.
- Production and QA have dedicated GCP projects and dedicated GKE clusters.
- Development uses a dedicated GCP project containing a pool of 2–3 GKE clusters.
- Each application namespace has its own NGINX controller and a dedicated GCP Load Balancer frontend IP.
- TLS terminates at the GCP Load Balancer. Traffic is then forwarded to that namespace's NGINX controller.
- Terraform provisions and manages infrastructure and platform onboarding resources; Helm deploys application workloads.
- Secrets are retrieved from Vault. GKE Workload Identity is preferred for access to supported GCP services.

---

## 2. Ownership and responsibility model

| Area | Central DevOps / Platform team | Application team |
|---|---|---|
| GCP projects and IAM foundations | Owns | Consumes approved access |
| GKE clusters and node pools | Owns | No cluster-admin ownership |
| Namespace creation and baseline | Owns and maintains | Uses assigned namespace |
| Dedicated NGINX controller | Provisions and maintains | Supplies app routing requirements |
| Dedicated GCP Load Balancer frontend and IP | Provisions and maintains | Supplies hostname requirements |
| DNS records and TLS configuration | Owns platform configuration | Requests application hostnames |
| Terraform modules and state | Owns | No direct platform-state changes |
| Reusable Helm charts and deployment standards | Owns | Supplies values and app-specific configuration |
| Application source code and Dockerfile | Provides pipeline integration | Owns |
| Unit/integration tests and code quality | Defines common gates | Owns application tests |
| Container image build and registry workflow | Operates central pipeline | Triggers through source changes |
| Application runtime and service configuration | Defines guardrails | Owns application configuration |
| Vault secret paths and access policy | Establishes platform integration and policy | Requests/uses authorized secrets |
| Application health and SLOs | Provides observability platform | Owns application-level SLOs and remediation |

The platform team should grant application teams namespace-scoped permissions rather than broad cluster-admin permissions.

---

## 3. Environment and cluster topology

### 3.1 Production

- One dedicated Production GCP project.
- One dedicated Production GKE cluster.
- One application namespace named `ns` for the complete Pavan application stack.
- One dedicated NGINX Ingress Controller deployed in `ns`.
- One dedicated GCP Load Balancer frontend IP associated with that namespace's NGINX backend.
- Production hostname: `pavan.company.com`.

### 3.2 QA

- One dedicated QA GCP project.
- One dedicated QA GKE cluster.
- Multiple namespaces, initially 2–3 (for example, `qa1`, `qa2`).
- Each namespace contains the complete application stack and its own dedicated NGINX Ingress Controller.
- Each namespace has its own dedicated GCP Load Balancer frontend IP.
- Example hostnames:
  - `pavan-qa1.company.com`
  - `pavan-qa2.company.com`

### 3.3 Development

- One dedicated Development GCP project.
- A pool of 2–3 GKE clusters.
- Multiple namespaces across the cluster pool (potentially around 30, subject to capacity and governance).
- Each developer/team namespace contains the complete application stack and its own dedicated NGINX Ingress Controller.
- Each namespace has its own dedicated GCP Load Balancer frontend IP.
- Example hostnames:
  - `pavan-dev1.company.com`
  - `pavan-dev2.company.com`

### 3.4 Environment topology diagram

```mermaid
flowchart TB
    subgraph PROD["Production GCP Project"]
      PC["Dedicated Production GKE Cluster"]
      subgraph PNS["Namespace: ns"]
        PAPP["Complete application stack"]
        PNG["Dedicated NGINX Ingress Controller"]
      end
      PLB["Dedicated GCP Load Balancer<br/>Frontend IP: PROD"]
      PLB --> PNG
      PAPP --- PNG
    end

    subgraph QA["QA GCP Project"]
      QC["Dedicated QA GKE Cluster"]
      subgraph Q1["Namespace: qa1"]
        Q1APP["Complete application stack"]
        Q1NG["Dedicated NGINX Controller"]
      end
      subgraph Q2["Namespace: qa2"]
        Q2APP["Complete application stack"]
        Q2NG["Dedicated NGINX Controller"]
      end
      Q1LB["Dedicated GCP Load Balancer<br/>Frontend IP: QA1"] --> Q1NG
      Q2LB["Dedicated GCP Load Balancer<br/>Frontend IP: QA2"] --> Q2NG
      Q1APP --- Q1NG
      Q2APP --- Q2NG
    end

    subgraph DEV["Development GCP Project"]
      DPOOL["2–3 GKE Cluster Pool"]
      subgraph D1["Namespace: dev1"]
        D1APP["Complete application stack"]
        D1NG["Dedicated NGINX Controller"]
      end
      subgraph D2["Namespace: dev2"]
        D2APP["Complete application stack"]
        D2NG["Dedicated NGINX Controller"]
      end
      D1LB["Dedicated GCP Load Balancer<br/>Frontend IP: DEV1"] --> D1NG
      D2LB["Dedicated GCP Load Balancer<br/>Frontend IP: DEV2"] --> D2NG
      D1APP --- D1NG
      D2APP --- D2NG
    end
```

The diagram shows representative namespaces, not every QA or development namespace. Each additional application namespace follows the same one-to-one ingress pattern.

---

## 4. Ingress and network request architecture

### 4.1 Confirmed ingress model

For every application namespace:

1. A dedicated GCP Load Balancer is provisioned.
2. The Load Balancer has its own frontend IP address.
3. The Load Balancer terminates TLS.
4. The Load Balancer forwards traffic to the NGINX Ingress Controller dedicated to that namespace.
5. NGINX applies namespace-local host/path routing rules.
6. NGINX routes requests to Kubernetes Services in the same namespace.
7. Services distribute traffic to the appropriate application Pods.

**DNS points to the GCP Load Balancer frontend IP**, not directly to an NGINX Pod IP. The NGINX controller is the backend target of the Load Balancer. The frontend IP and the NGINX backend endpoint are different parts of the traffic path.

The specific GCP Load Balancer implementation and backend attachment mechanism (for example, the selected Application Load Balancer mode and NEG/backend configuration) must be standardized in the Terraform implementation. The design requires a dedicated frontend IP and an isolated backend association per namespace.

### 4.2 DNS and ingress mapping

| Environment | GCP project / cluster | Namespace | Hostname | DNS target |
|---|---|---|---|---|
| Production | Production project / cluster | `ns` | `pavan.company.com` | Dedicated Production LB frontend IP |
| QA | QA project / cluster | `qa1` | `pavan-qa1.company.com` | Dedicated QA1 LB frontend IP |
| QA | QA project / cluster | `qa2` | `pavan-qa2.company.com` | Dedicated QA2 LB frontend IP |
| Development | Development project / cluster pool | `dev1` | `pavan-dev1.company.com` | Dedicated DEV1 LB frontend IP |
| Development | Development project / cluster pool | `dev2` | `pavan-dev2.company.com` | Dedicated DEV2 LB frontend IP |

Production intentionally uses the clean hostname without a namespace suffix. QA and development hostnames include their namespace/environment identifier.

### 4.3 End-user request flow

```mermaid
flowchart TD
    U["End User / Client"] --> DNS["DNS lookup<br/>pavan-qa1.company.com"]
    DNS --> IP["Dedicated QA1 GCP Load Balancer<br/>Frontend IP"]
    IP --> TLS["TLS termination<br/>Certificate managed at GCP LB"]
    TLS --> NGINX["QA1 namespace's dedicated<br/>NGINX Ingress Controller"]
    NGINX --> RULES["Namespace-local Ingress rules"]
    RULES --> SVC["Kubernetes Services<br/>frontend / API / worker endpoints"]
    SVC --> PODS["Application Pods<br/>complete app stack"]
    PODS --> DATA["Required data/services<br/>Cloud SQL or other DB, Redis, Kafka, etc."]
    DATA --> PODS
    PODS --> SVC
    SVC --> NGINX
    NGINX --> IP
    IP --> U
```

The data services shown are examples. Their actual deployment location (managed GCP services, external services, or in-cluster workloads) must match the implementation.

### 4.4 Namespace-local routing example

A namespace can contain multiple Kubernetes Services for the application's components. NGINX routes traffic based on host and path rules.

| Host | Path | Namespace-local destination |
|---|---|---|
| `pavan-qa1.company.com` | `/` | `frontend-service` |
| `pavan-qa1.company.com` | `/api` | `backend-service` |
| `pavan-qa1.company.com` | `/auth` | `auth-service` |

The same reusable Helm chart can be installed into `ns`, `qa1`, `qa2`, `dev1`, and other namespaces with environment-specific values, including hostname, replica count, resource requests/limits, and feature configuration.

### 4.5 Ingress isolation requirements

Each NGINX controller should:

- Watch only its own namespace.
- Use namespace-scoped RBAC wherever supported by the controller's operating mode.
- Have a distinct Kubernetes Service/backend association.
- Be associated with only its namespace's dedicated GCP Load Balancer backend.
- Have resource requests/limits and availability settings.
- Use controlled configuration and version upgrades through the platform pipeline.

Avoid a shared NGINX controller that watches all application namespaces; that is not the target design.

---

## 5. Application deployment and runtime architecture

Each namespace contains a complete instance of the application stack. A namespace may include:

- Frontend Pods and Services.
- API/backend Pods and Services.
- Authentication or other supporting application services.
- Background workers and scheduled workloads.
- Namespace-local ConfigMaps and Secrets references.
- Ingress resources consumed by that namespace's dedicated NGINX controller.
- Application-specific service accounts and policies.

The number of services does not determine the number of namespaces. A complete application with 20–30 microservices can remain in one namespace for that deployment instance.

### Runtime configuration and identity

- Use ConfigMaps for non-sensitive configuration.
- Use HashiCorp Vault for secrets such as database credentials, API tokens, and other sensitive runtime values.
- Prefer GKE Workload Identity for access to supported GCP APIs and services.
- Avoid distributing long-lived GCP service-account JSON keys to Pods where Workload Identity is supported.
- Apply least-privilege IAM and Vault policies per workload or application identity.
- For non-GCP systems such as Kafka, configure the authentication mechanism supported by that system; Workload Identity does not automatically authenticate every external service.

---

## 6. Central platform repository and application repositories

### 6.1 Repository separation

The central platform repository contains reusable platform lifecycle code, for example:

```text
enterprise-devops-platform/
├── ggl-infra-terraform/
│   ├── modules/
│   ├── environments/
│   │   ├── production/
│   │   ├── qa/
│   │   └── development/
│   └── ...
├── ggl-deployments-helm/
│   ├── charts/
│   ├── values/
│   │   ├── production/
│   │   ├── qa/
│   │   └── development/
│   └── ...
├── ggl-pipelines-cicd/
│   ├── harness/
│   ├── policies/
│   └── ...
└── docs/
    └── architecture/
```

This is a logical organization. Directory names and exact contents should be aligned with the actual repository structure.

Each application team maintains its own source repository, for example:

```text
application-team-a-service/
├── src/
├── tests/
├── Dockerfile
├── application-config/
└── ...
```

The central pipeline references the application repository and its build context. Application source code does not need to be copied into the central platform repository.

### 6.2 Application CI/CD flow

```mermaid
flowchart LR
    DEV["Application Developer"] --> REPO["Application team's Git repository"]
    REPO --> CI["Central CI pipeline"]
    CI --> CHECKS["PR checks, tests,<br/>quality and policy gates"]
    CHECKS --> BUILD["Build container image"]
    BUILD --> SCAN["Image scan and SBOM"]
    SCAN --> REG["Container Artifact Registry"]
    REG --> CD["Harness CD pipeline"]
    CD --> HELM["Reusable Helm chart<br/>+ namespace/environment values"]
    HELM --> TARGET["Assigned GKE cluster<br/>and application namespace"]
    TARGET --> RUN["Application stack running"]
```

Recommended pipeline stages:

1. Detect source change or approved deployment request.
2. Checkout the application team's repository.
3. Run unit tests, integration tests, linting, and quality checks.
4. Build the container image.
5. Scan the image and generate an SBOM.
6. Push the immutable image to Artifact Registry.
7. Trigger the Harness deployment pipeline.
8. Select the approved environment, cluster, and namespace.
9. Deploy using the centrally maintained Helm chart and environment-specific values.
10. Run deployment verification and health checks.
11. Promote the same immutable image through environments according to release policy.

Production deployments should include an explicit approval gate and a documented rollback strategy.

---

## 7. Infrastructure provisioning and namespace onboarding

Infrastructure provisioning is separate from application build and release.

### 7.1 Infrastructure lifecycle

```mermaid
flowchart TD
    CHANGE["Infrastructure change / onboarding request"] --> PR["Terraform pull request"]
    PR --> VALIDATE["Format, validate,<br/>lint and security checks"]
    VALIDATE --> OPA["OPA policy checks"]
    OPA --> PLAN["Terraform plan"]
    PLAN --> APPROVAL["Review and approval<br/>(mandatory for Production)"]
    APPROVAL --> APPLY["Harness IACM / controlled Terraform apply"]
    APPLY --> GCP["GCP project resources,<br/>GKE, IAM and networking"]
    GCP --> NS["Namespace baseline"]
    NS --> INGRESS["Dedicated NGINX controller"]
    INGRESS --> LB["Dedicated GCP Load Balancer<br/>and frontend IP"]
    LB --> DNS["DNS record and TLS configuration"]
    DNS --> READY["Namespace ready for application deployment"]
```

### 7.2 Namespace onboarding checklist

For each new application namespace, the platform pipeline should provision or configure:

- Namespace and ownership/environment labels.
- Namespace-scoped RBAC and service accounts.
- ResourceQuota and LimitRange.
- NetworkPolicies, including default-deny posture with explicit required flows.
- Pod Security Admission or equivalent workload security controls.
- Dedicated NGINX Ingress Controller and namespace-scoped permissions.
- Dedicated GCP Load Balancer frontend IP and namespace-specific backend association.
- DNS record mapped to the Load Balancer frontend IP.
- TLS certificate and certificate lifecycle configuration at the GCP Load Balancer.
- Vault integration and least-privilege secret access.
- Workload Identity bindings for supported GCP API access.
- Monitoring, logging, tracing, alerting, and ownership metadata.
- Application deployment permissions for the owning team.

The platform team should maintain a repeatable onboarding module or pipeline rather than manually building each namespace.

---

## 8. Security and governance

### Identity and access

- Use least-privilege IAM roles at project and resource levels.
- Use Workload Identity for supported GCP service access.
- Keep application-team permissions namespace-scoped.
- Separate platform-admin access from application deployment access.
- Use OIDC federation for CI/CD identity where supported; avoid static credentials.

### Workload and network isolation

- Use namespace-scoped RBAC for the dedicated NGINX controller.
- Apply ResourceQuota and LimitRange to prevent noisy-neighbor resource exhaustion.
- Use NetworkPolicies to restrict lateral traffic between namespaces and workloads.
- Restrict ingress paths to the intended Load Balancer/controller chain.
- Apply Pod Security controls and container image security policies.
- Ensure each namespace's Load Balancer backend cannot unintentionally route to another namespace's controller.

### Secrets

- Store secrets in Vault, not in Git.
- Do not put secret values in Helm values files or Terraform state unless the handling and encryption model explicitly supports it.
- Prefer runtime secret retrieval or a supported Vault integration.
- Rotate credentials and audit access.

### Policy and change management

- Run Terraform validation and security checks before apply.
- Enforce OPA policies for infrastructure and deployment guardrails.
- Require review and approval for Production changes.
- Maintain immutable image references and traceable releases.
- Protect remote Terraform state with access controls, encryption, versioning, and state locking where supported by the backend.

---

## 9. Observability and operations

Observability should be consistent across environments while preserving namespace and environment attribution.

Recommended telemetry flow:

```mermaid
flowchart LR
    APP["Application Pods"] --> OTEL["OpenTelemetry SDK / Collector"]
    NGINX["Namespace NGINX Controllers"] --> OTEL
    OTEL --> METRICS["Metrics backend<br/>Prometheus-compatible"]
    OTEL --> LOGS["Central log platform"]
    OTEL --> TRACES["Trace backend"]
    METRICS --> DASH["Grafana dashboards"]
    LOGS --> ALERT["Alerting / incident response"]
    TRACES --> DASH
```

The exact backends may include Prometheus, Grafana, Sentry, and other approved tools already used by the organization. Configure exporters and integrations explicitly; do not assume every managed database or external dependency automatically emits OpenTelemetry telemetry.

Recommended operational controls:

- Dashboards by project, cluster, namespace, application, and service.
- Alerts for availability, latency, error rate, saturation, and ingress health.
- NGINX metrics and access/error logs.
- Application logs, metrics, and distributed traces.
- Deployment markers and release correlation.
- Namespace ownership labels for chargeback/showback.
- Capacity monitoring for each development cluster and namespace.

---

## 10. Availability, scaling, and resilience

Production should be designed for the required service-level objectives. At minimum, evaluate:

- Multi-zone GKE node distribution.
- Multiple replicas for critical stateless services.
- Pod topology spread constraints and anti-affinity where appropriate.
- Horizontal Pod Autoscaling and cluster autoscaling.
- PodDisruptionBudgets for critical workloads.
- NGINX controller availability and upgrade strategy.
- Load Balancer health checks and backend health.
- Database high availability, backup, restore testing, and point-in-time recovery where supported.
- Tested application rollback and image promotion procedures.
- Defined RTO and RPO for critical application data.

QA and development can use different availability and capacity profiles, but the differences should be explicit and managed through environment values or Terraform configuration.

---

## 11. Important implementation decisions and validation points

The architecture confirms a dedicated Load Balancer frontend IP and dedicated NGINX backend for every application namespace. The following details still need to be finalized during implementation:

1. **GCP Load Balancer mode:** Select the exact GCP Application Load Balancer type and backend integration supported by the chosen GKE/NGINX design.
2. **Backend attachment:** Define whether the NGINX Service is exposed through NEGs or another supported backend mechanism. Validate health checks, firewall rules, and backend protocol.
3. **TLS lifecycle:** Define certificate provisioning, renewal, ownership, and whether certificates are managed through Certificate Manager or another approved GCP mechanism.
4. **Frontend IP allocation:** Use reserved static frontend IPs and manage them through Terraform.
5. **DNS automation:** Define the authoritative DNS zone and automated record lifecycle. Ensure record deletion is coordinated with Load Balancer teardown.
6. **Load Balancer scale and quota:** A dedicated Load Balancer per namespace increases isolation but also increases cost, quota consumption, and operational objects. Validate GCP quotas and budget for the expected number of development namespaces.
7. **Controller isolation:** Confirm that each NGINX controller watches only its own namespace and cannot modify or route traffic for another namespace.
8. **GitOps ownership:** If GitOps is introduced, define whether it or Harness CD is the single source of truth for each deployed resource. Avoid competing reconcilers.
9. **Data services:** Decide which dependencies are managed GCP services, external services, or in-cluster workloads, and document network/authentication paths.
10. **Development cluster placement:** Define how namespaces are assigned across the 2–3 development clusters, including capacity limits and migration/rebalancing procedures.

### Important cost and scale consideration

With one dedicated GCP Load Balancer per namespace, the number of Load Balancers grows with the number of application namespaces. This is an intentional isolation choice, but it should be included in the platform cost model, quota planning, Terraform lifecycle automation, monitoring, and operational runbooks.

---

## 12. Architecture summary

The target platform separates ownership and lifecycle responsibilities:

- **Central DevOps / Platform team:** owns GCP foundations, GKE, Terraform, namespace onboarding, per-namespace NGINX controllers, per-namespace GCP Load Balancers, DNS/TLS platform configuration, reusable Helm charts, policy, and platform observability.
- **Application teams:** own source code, tests, Dockerfiles, application configuration, and application-level release readiness.
- **Central CI/CD:** connects to application repositories, builds and scans immutable images, stores them in Artifact Registry, and deploys them through Harness using centrally governed Helm charts.
- **Runtime traffic:** DNS resolves to the namespace's dedicated GCP Load Balancer frontend IP; TLS terminates at that Load Balancer; traffic is forwarded to that namespace's dedicated NGINX controller; NGINX routes to Services and Pods in the same namespace.
- **Isolation:** Production and QA are isolated by dedicated projects and clusters; development uses its own project and a 2–3 cluster pool; each application deployment instance is isolated in its own namespace with its own ingress path.

**The defining unit of application isolation is the namespace, and each namespace has its own complete application stack, dedicated NGINX Ingress Controller, and dedicated GCP Load Balancer frontend IP.**
