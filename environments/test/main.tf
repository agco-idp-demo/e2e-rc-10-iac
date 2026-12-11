# Copyright 2026 Google. This software is provided as-is, without warranty or
# representation for any use or purpose. Your use of it is subject to your
# agreement with Google.

module "ml_modeling_gp" {
  source = "git::https://github.com/agco-idp-demo/ai-platform-foundation-modules.git//modules/cloud/gcp/ml-modeling-gp?ref=v1.0.0"

  project_id          = var.project_id
  gke_hub_project_id  = var.gke_hub_project_id
  tenant_namespace    = "workspace-e2e-rc-10"
  wif_project_number  = var.wif_project_number
  wif_pool_id         = var.wif_pool_id
  service_accounts    = var.service_accounts
  default_location    = var.default_location
  labels              = merge(var.labels, { project_id = var.project_id })
  storage_buckets     = var.storage_buckets
  mlflow_integrations = var.mlflow_integrations
}
