package terraform.gke.workload_identity

# Enforce Workload Identity Annotation on Kubernetes Service Accounts
deny[msg] {
    resource := input.resource_changes[_]
    resource.type == "kubernetes_service_account"
    not resource.change.after.metadata[_].annotations["iam.gke.io/gcp-service-account"]
    msg := sprintf("Kubernetes Service Account '%v' must specify the 'iam.gke.io/gcp-service-account' annotation for GKE Workload Identity compliance.", [resource.name])
}
