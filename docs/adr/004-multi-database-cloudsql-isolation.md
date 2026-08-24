# ADR 004: Multi-Instance Cloud SQL Workload Isolation

* **Status**: Accepted
* **Date**: 2026-08-24
* **Authors**: Database & Data Infrastructure Team

## Context & Problem Statement
Running transactional REST microservices, high-memory vector search queries (`pgvector`), and heavy telemetry analytics on a single database instance creates resource contention ("noisy-neighbor" syndrome). High CPU/RAM spikes during vector index builds can freeze transactional REST API requests.

## Decision Drivers
* **Workload Isolation**: CPU/RAM-heavy vector index generation (`HNSW`) must not degrade low-latency API transactions.
* **Engine-Level Flag Tuning**: Vector databases require specialized PostgreSQL flags (`maintenance_work_mem = 1GB`, `shared_buffers = 4GB`), whereas transactional databases require higher connection pools (`max_connections = 500`).
* **Independent Scalability**: Storage and compute tiers must scale independently based on workload type.

## Decision Outcome
Chosen Solution: **Multi-Instance Workload-Isolated Cloud SQL PostgreSQL Topology**.

### Database Instances Provisioned
1. **`transactional_db`**: Cloud SQL PostgreSQL 15 (`e2-standard-4`, `max_connections = 500`) servicing core REST APIs.
2. **`vector_db`**: Cloud SQL PostgreSQL 15 (`db-custom-4-16384`, `max_connections = 250`, `maintenance_work_mem = 1GB`, `shared_buffers = 4GB`) servicing RAG embeddings & `pgvector` search.
3. **`analytics_db`**: Cloud SQL PostgreSQL 15 (`db-custom-8-32768`, `max_connections = 150`) servicing telemetry logs and model evaluation metrics.

### Positive Consequences
* **Guaranteed SLA & Isolation**: Vector search index builds can consume 100% of `vector_db` CPU/RAM without impacting `transactional_db` latency.
* **Custom Engine Flag Optimization**: Each instance is tuned specifically for its query profile.
