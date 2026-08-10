variable "project_id" {
  type        = string
  description = "GCP Project ID"
  default     = "ggl-devops-prod"
}

variable "namespace" {
  type        = string
  description = "Target Kubernetes namespace"
  default     = "prod-apps"
}

variable "services" {
  type        = list(string)
  description = "List of GenAI microservices & observability runners requiring GKE Workload Identity"
  default     = ["llm-gateway", "prompt-orchestrator", "vector-ingestion", "model-eval-analytics", "otel-collector", "langsmith-observability", "nemo-guardrails", "agent-tool-registry"]
}
