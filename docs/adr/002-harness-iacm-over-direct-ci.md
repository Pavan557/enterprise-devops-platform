# ADR 002: Harness IACM & Policy Governance over Direct CI Scripting

* **Status**: Accepted
* **Date**: 2026-08-24
* **Authors**: Platform Engineering Team

## Context & Problem Statement
Executing `terraform apply` directly inside generic CI runners (e.g. raw GitHub Actions bash scripts or Jenkins jobs) lacks native workspace state management, Open Policy Agent (OPA) pre-apply policy enforcement, RBAC approval gates, and centralized execution audit trails.

## Decision Drivers
* **Pre-Apply Policy Enforcement**: Security policies (e.g., blocking public IPs, mandating deletion protection) must be evaluated *before* state mutation.
* **Workspace Isolation**: State files must be segregated by environment and target resource (`<env>_<resource>_<workload>_workspace`).
* **Auditability & Compliance**: Enterprise compliance requires cryptographically signed execution logs and policy evaluation records.

## Considered Options
1. **Direct Runner Scripting (`terraform apply` via GitHub Actions / Jenkins)**: Inflexible, difficult to enforce mandatory OPA policy gates.
2. **Harness IACM (Infrastructure-as-Code Management) (Selected)**: Declarative 3-stage building blocks (`Pre-Setup Vault`, `Manage Workspace`, `TF Execution`) with integrated OPA policy scanning.

## Decision Outcome
Chosen Option: **Option 2 (Harness IACM)**.

### Positive Consequences
* **OPA Policy Scanning**: Automatically evaluates Rego security policies against `terraform plan` JSON before executing `apply`.
* **Dynamic Workspace Resolution**: Workspaces are named deterministically (`prod_gke-cluster_all_workspace`) and resolved keylessly via OIDC connectors.
* **Granular DB Execution**: Supports dynamic `TARGET_DB` variables (`all`, `transactional_db`, `vector_db`, `analytics_db`).
