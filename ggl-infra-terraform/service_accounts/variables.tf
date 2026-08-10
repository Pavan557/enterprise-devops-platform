variable "project_id" {
  type        = string
  description = "GCP Project ID"
  default     = "ggl-devops-prod"
}

variable "templates_dir" {
  type        = string
  description = "Directory containing YAML Service Account templates"
  default     = "templates"
}
