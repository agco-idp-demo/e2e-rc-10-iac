# Copyright 2026 Google. This software is provided as-is, without warranty or
# representation for any use or purpose. Your use of it is subject to your
# agreement with Google.

variable "project_id" {
  type        = string
  description = "Target GCP Project ID provisioned by Project Factory."

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "The project_id variable must be a valid GCP project ID."
  }
}

variable "region" {
  type        = string
  description = "Target GCP Region for tenant resources."
  default     = "europe-west3"
}

variable "gke_hub_project_id" {
  type        = string
  description = "Hub GCP Project ID hosting the shared GKE cluster for Workload Identity bindings."

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.gke_hub_project_id))
    error_message = "The gke_hub_project_id variable must be a valid non-empty GCP project ID."
  }
}

variable "wif_project_number" {
  type        = string
  description = "GCP project number hosting the shared GitHub Actions Workload Identity Pool."

  validation {
    condition     = can(regex("^[1-9][0-9]{0,18}$", trimspace(var.wif_project_number)))
    error_message = "The wif_project_number variable must be a valid positive numeric GCP project number."
  }
}

variable "wif_pool_id" {
  type        = string
  description = "Workload Identity Pool ID used for GitHub Actions OIDC federation."
  default     = "shared-pool"

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{2,30}[a-z0-9]$", trimspace(var.wif_pool_id)))
    error_message = "The wif_pool_id variable must be a valid Workload Identity Pool ID."
  }
}

variable "service_accounts" {
  type = list(object({
    account_id                      = string
    display_name                    = optional(string, "")
    description                     = optional(string, "")
    ksa_name                        = optional(string, "")
    permissions                     = optional(list(string), [])
    create_service_account          = optional(bool, true)
    allow_self_act_as               = optional(bool)
    github_wif_repositories         = optional(list(string), [])
    github_wif_allowed_environments = optional(list(string), [])
    impersonators                   = optional(list(string), [])
  }))
  description = "List of service accounts, KSA names, IAM permissions, adoption flag, self-actAs, Path 2b GitHub WIF repositories and allowed environments, and SA TokenCreator impersonators."
  default     = []
}

variable "default_location" {
  type        = string
  description = "Default GCS location applied when a bucket does not specify a location."
  default     = "europe-west3"
}

variable "labels" {
  type        = map(string)
  description = "Module-level GCP labels merged onto all provisioned storage buckets."
  default     = {}
}

variable "storage_buckets" {
  type = map(object({
    name                  = optional(string)
    location              = optional(string)
    storage_class         = optional(string, "STANDARD")
    force_destroy         = optional(bool, false)
    versioning_enabled    = optional(bool, false)
    retention_period_days = optional(number)
    retention_is_locked   = optional(bool, false)
    kms_key_name          = optional(string)
    labels                = optional(map(string), {})
    lifecycle_rules = optional(list(object({
      action = object({
        type          = string
        storage_class = optional(string)
      })
      condition = object({
        age                        = optional(number)
        created_before             = optional(string)
        with_state                 = optional(string)
        matches_storage_class      = optional(list(string))
        matches_prefix             = optional(list(string))
        matches_suffix             = optional(list(string))
        num_newer_versions         = optional(number)
        days_since_noncurrent_time = optional(number)
      })
    })), [])
  }))
  description = "Map of GCS bucket configurations keyed by logical bucket identifier."
  default     = {}
}

# --- Central MLflow Server Integration & Model Artifact Storage Configuration ---

variable "mlflow_integrations" {
  type = map(object({
    central_sa_email               = string
    tracking_uri                   = string
    artifacts_bucket_key           = optional(string, "artifacts")
    artifacts_bucket_name          = optional(string, "")
    ml_runner_sa_account_id        = optional(string, "ml-modeling-sa")
    cluster_accessor_sa_account_id = optional(string, "sa-shared-gke-accessor")
    labels                         = optional(map(string), {})
  }))
  description = "Central MLflow integration configurations keyed by logical integration identifier (validated by the ml-modeling-gp module)."
  default     = {}
  nullable    = false
}
