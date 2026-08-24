variable "project_id" {
  type        = string
  description = "GCP Project ID"
}

variable "region" {
  type        = string
  description = "GCP Region for GKE cluster"
}

variable "environment" {
  type        = string
  description = "Environment name (prod or staging)"
  default     = "prod"
}

variable "cluster_name" {
  type        = string
  description = "GKE Cluster Name"
}

variable "network_name" {
  type        = string
  description = "VPC Network name or resource path"
}

variable "subnetwork_name" {
  type        = string
  description = "VPC Subnetwork name or resource path"
}

variable "node_locations" {
  type        = list(string)
  description = "Explicit list of GKE worker node availability zones for multi-zone HA"
  default     = ["us-central1-a", "us-central1-b", "us-central1-c"]
}

variable "cluster_ipv4_cidr_block" {
  type        = string
  description = "GKE Pod IPv4 CIDR block allocation"
  default     = "/16"
}

variable "services_ipv4_cidr_block" {
  type        = string
  description = "GKE Services IPv4 CIDR block allocation"
  default     = "/20"
}

variable "master_ipv4_cidr_block" {
  type        = string
  description = "GKE Private Master IPv4 CIDR block"
  default     = "172.16.0.0/28"
}

variable "enable_nap" {
  type        = bool
  description = "Enable Node Auto-Provisioning (NAP) for scale-to-zero cost optimization"
  default     = false
}

variable "cpu_node_pool" {
  type = object({
    name         = string
    machine_type = string
    min_nodes    = number
    max_nodes    = number
  })
  description = "Configuration specs for baseline CPU node pool"
}

variable "gpu_node_pool" {
  type = object({
    name         = string
    machine_type = string
    gpu_type     = string
    min_nodes    = number
    max_nodes    = number
  })
  description = "Configuration specs for dedicated GPU node pool"
}

variable "spot_node_pool" {
  type = object({
    name         = string
    machine_type = string
    min_nodes    = number
    max_nodes    = number
  })
  description = "Configuration specs for Spot preemptible node pool"
}
