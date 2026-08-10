terraform {
  required_version = ">= 1.5.7"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
}

# Dynamically parse all YAML SA templates from templates/ directory
locals {
  template_files = fileset(path.module, "${var.templates_dir}/*.yaml")
  sa_templates   = { for f in local.template_files : yamldecode(file("${path.module}/${f}")).account_id => yamldecode(file("${path.module}/${f}")) }

  # Flatten role bindings for google_project_iam_member
  role_bindings = flatten([
    for sa_id, sa in local.sa_templates : [
      for role in sa.roles : {
        account_id = sa_id
        role       = role
      }
    ]
  ])
}

# Create GCP Service Accounts dynamically from templates
resource "google_service_account" "service_accounts" {
  for_each = local.sa_templates

  account_id   = each.value.account_id
  display_name = each.value.display_name
  description  = lookup(each.value, "description", "Provisioned via DevOps SA Template Engine")
  project      = var.project_id
}

# Bind IAM roles to GCP Service Accounts
resource "google_project_iam_member" "sa_roles" {
  for_each = {
    for b in local.role_bindings : "${b.account_id}-${b.role}" => b
  }

  project = var.project_id
  role    = each.value.role
  member  = "serviceAccount:${google_service_account.service_accounts[each.value.account_id].email}"
}
