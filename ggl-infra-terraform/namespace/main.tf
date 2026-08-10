terraform {
  required_version = ">= 1.5.7"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
  }
}

# Provision Kubernetes Namespace for GenAI Platform
resource "kubernetes_namespace" "ns" {
  metadata {
    name = var.namespace_name
    labels = {
      environment                          = "production"
      "istio-injection"                    = "enabled"
      "pod-security.kubernetes.io/enforce" = "baseline"
      "platform.ggl.cloud/domain"          = "generative-ai"
    }
  }
}

# Central K8s Secret containing Vault-synced secrets (~100+ keys structure)
resource "kubernetes_secret" "central_secrets" {
  metadata {
    name      = "central-vault-secrets"
    namespace = kubernetes_namespace.ns.metadata[0].name
  }

  data = {
    "OPENAI_API_KEY"           = "sk-proj-vault-synced-openai-key-placeholder"
    "ANTHROPIC_API_KEY"        = "sk-ant-vault-synced-anthropic-key-placeholder"
    "SENTRY_DSN"               = "https://aiPlatformKey@sentry.ggl.cloud/450912"
    "LANGSMITH_API_KEY"        = "lsv2_pt_vault_synced_langsmith_key_placeholder"
    "LANGSMITH_PROJECT"        = "ggl-genai-production"
    "OTEL_EXPORTER_SENTRY_DSN" = "https://aiPlatformKey@sentry.ggl.cloud/450912"
    "KAFKA_BROKERS"            = "kafka-cluster-kafka-bootstrap.prod-apps.svc:9092"
    "PGVECTOR_URL"             = "postgresql://ai_user:vault_pass@10.100.0.15:5432/ai_vector_db"
    "GUARDRAILS_AUTH_TOKEN"    = "guardrails-secret-token-placeholder"
    "REDIS_VECTOR_CACHE"       = "redis://redis-cluster.prod-apps.svc:6379/0"
    "VAULT_AGENT_ROLE"         = "gke-genai-approle"
  }

  type = "Opaque"
}

# Provision GCS Buckets for RAG Document Ingestion & Model Cache
resource "google_storage_bucket" "ns_buckets" {
  name                     = "${var.project_id}-${var.namespace_name}-rag-documents"
  location                 = "US"
  force_destroy            = false
  public_access_prevention = "enforced"

  uniform_bucket_level_access = true
}

# Private DNS Record Sets for AI services
resource "google_dns_record_set" "private_dns" {
  for_each     = toset(var.subdomains)
  name         = "${each.key}.${var.domain_name}."
  type         = "A"
  ttl          = 300
  managed_zone = "ggl-private-zone"
  rrdatas      = ["10.100.10.50"]
}
