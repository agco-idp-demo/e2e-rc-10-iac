# Copyright 2026 Google. This software is provided as-is, without warranty or
# representation for any use or purpose. Your use of it is subject to your
# agreement with Google.

output "project_id" {
  description = "Target GCP project ID."
  value       = module.ml_modeling_gp.project_id
}

output "tenant_namespace" {
  description = "Resolved Kubernetes namespace used for Workload Identity bindings."
  value       = module.ml_modeling_gp.tenant_namespace
}

output "service_accounts" {
  description = "Map of created and adopted service accounts, keyed by account_id."
  value       = module.ml_modeling_gp.service_accounts
}

output "ml_runner_service_account_email" {
  description = "Email of the primary ML pipeline runner service account (ml-modeling-sa), or null if none is configured."
  value       = module.ml_modeling_gp.ml_runner_service_account_email
}

output "bucket_names" {
  description = "Map of logical bucket keys to provisioned GCS bucket names."
  value       = module.ml_modeling_gp.bucket_names
}

output "staging_bucket_url" {
  description = "GCS URL (gs://<bucket_name>) of the EU MLOps staging bucket when provisioned, else null."
  value       = module.ml_modeling_gp.staging_bucket_url
}

output "mlflow_artifact_root" {
  description = "Primary GCS artifact root URI (gs://<bucket>/) for MLflow model artifacts when configured, else null."
  value       = module.ml_modeling_gp.mlflow_artifact_root
}
