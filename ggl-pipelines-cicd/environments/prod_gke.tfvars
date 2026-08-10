# Production GKE Platform Variables (Enterprise GenAI Platform)
project_id       = "ggl-devops-prod"
region           = "us-central1"
db_instance_name = "ggl-prod-ai-vector-db"
tier             = "db-custom-8-32768"
namespace_name   = "prod-apps"
domain_name      = "ai.internal.ggl.cloud"
services         = ["llm-gateway", "prompt-orchestrator", "vector-ingestion", "model-eval-analytics", "otel-collector", "langsmith-observability", "nemo-guardrails", "agent-tool-registry"]
