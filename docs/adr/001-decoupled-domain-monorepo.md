# ADR 001: Decoupled Domain Monorepo Architecture

* **Status**: Accepted
* **Date**: 2026-08-24
* **Authors**: Platform Engineering Team

## Context & Problem Statement
When scaling enterprise cloud infrastructure, microservices deployment specifications, and CI/CD pipelines, organizations often struggle between maintaining hundreds of fragmented repositories versus a single monolithic repository. We needed an architectural specification pattern that cleanly segregates lifecycle domains while preserving unified platform visibility.

## Decision Drivers
* **Domain Ownership**: Infrastructure teams manage Terraform IaC, App teams manage Helm values, and Release/DevOps teams manage Harness CI/CD pipelines.
* **Independent Versioning**: Infrastructure modules, Helm charts, and CI/CD pipeline definitions must evolve independently without coupling release cycles.
* **Auditability & Compliance**: Security auditors require clear visibility into how IaC policies, deployment specifications, and delivery pipelines interact.

## Considered Options
1. **Single Monolithic Repository**: Everything in one directory without domain separation.
2. **Three Decoupled Repositories**: Completely isolated repositories without unified specification mapping.
3. **Decoupled Domain Monorepo (Selected)**: An umbrella monorepo containing three decoupled lifecycle domains (`ggl-infra-terraform`, `ggl-deployments-helm`, `ggl-pipelines-cicd`).

## Decision Outcome
Chosen Option: **Option 3 (Decoupled Domain Monorepo)**.

### Positive Consequences
* **Clean Separation of Concerns**: Each folder represents an independent git domain with its own `.gitignore`, `README.md`, and versioning rules.
* **Atomic Version Control**: Architectural changes across Terraform IaC, Helm charts, and Harness pipelines can be reviewed atomically in a single Pull Request.
* **Enterprise Specification Reference**: Acts as an enterprise-grade reference architecture for AI & microservices infrastructure.

### Negative Consequences
* Requires clear directory governance and `.gitignore` configuration to prevent cross-domain file pollution.
