variable "project_id" {
  type        = string
  description = "GCP Project ID"
  default     = "ggl-devops-prod"
}

variable "namespace_name" {
  type        = string
  description = "Kubernetes Namespace name to provision"
  default     = "prod-apps"
}

variable "domain_name" {
  type        = string
  description = "Base private DNS zone domain"
  default     = "ai.internal.ggl.cloud"
}

variable "subdomains" {
  type        = list(string)
  description = "Private DNS subdomains for GenAI platform services & observability"
  default     = ["llm-gateway", "prompt-orchestrator", "vector-ingestion", "otel-collector", "langsmith", "nemo-guardrails", "agent-tool-registry", "prometheus", "grafana", "kafka", "sentry", "vault"]
}
