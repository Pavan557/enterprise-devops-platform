# Staging GKE Platform Variables (Enterprise GenAI Platform)
project_id       = "ggl-devops-staging"
region           = "us-central1"
db_instance_name = "ggl-staging-ai-vector-db"
tier             = "db-custom-2-7680"
namespace_name   = "staging-apps"
domain_name      = "staging-ai.internal.ggl.cloud"
services         = ["llm-gateway", "prompt-orchestrator", "vector-ingestion", "model-eval-analytics", "otel-collector", "langsmith-observability", "nemo-guardrails", "agent-tool-registry"]
