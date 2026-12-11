# Copyright 2026 Google. This software is provided as-is, without warranty or
# representation for any use or purpose. Your use of it is subject to your
# agreement with Google.

region             = "europe-west3"
gke_hub_project_id = "agco-ws1-pso"
wif_project_number = "33236004616"
wif_pool_id        = "shared-pool"

service_accounts = [
  {
    account_id   = "sa-cluster-accessor"
    display_name = "Shared Services GKE Cluster Accessor SA"
    description  = "Dedicated Google Service Account for tenant workloads executing on the shared GKE cluster via Workload Identity keyless authentication."
    ksa_name     = "ksa-cluster-accessor"
    permissions  = []
  },
  {
    account_id                      = "ml-modeling-sa"
    create_service_account          = true
    display_name                    = "Tenant ML Runner SA"
    description                     = "Dedicated Google Service Account for tenant ML model training, evaluation, and pipeline runner execution."
    ksa_name                        = "ml-modeling-ksa"
    allow_self_act_as               = true
    github_wif_repositories         = ["agco-idp-demo/e2e-rc-10-app"]
    github_wif_allowed_environments = ["test"]
    impersonators                   = []
    permissions = [
      "roles/aiplatform.user",
      "roles/storage.objectAdmin",
      "roles/secretmanager.secretAccessor",
      "roles/cloudbuild.builds.builder",
      "roles/cloudbuild.builds.editor",
      "roles/compute.viewer",
      "roles/cloudquotas.viewer",
      "roles/pubsub.publisher",
      "roles/bigquery.jobUser",
      "roles/bigquery.dataViewer",
      "roles/logging.logWriter",
      "roles/monitoring.metricWriter",
      "roles/cloudtrace.agent",
    ]
  }
]

default_location = "europe-west3"

# Module-level governance and FinOps cost-allocation labels applied to all tenant storage buckets.
labels = {
  tenant           = "e2e-rc-10"
  environment      = "test"
  billing_code     = "cc-1001042"
  business_unit    = "ai-platform"
  application_name = "agco-vision-platform"
  brand_alignment  = "fendt"
  cost_center      = "1001042"
  owner            = "guest"
  managed_by       = "terraform"
}

# Canonical ML modeling tenant storage buckets:
# - raw-images: 90-day retention policy to protect ingested training datasets from premature deletion.
# - artifacts: object versioning enabled to preserve model weights and evaluation history.
# - telemetry: lifecycle transition to COLDLINE after 90 days to reduce long-term storage costs.
# - eu-mlops-staging: EU multi-region Vertex AI / Cloud Build staging bucket (no retention policy, 30-day source/ cleanup).
storage_buckets = {
  "raw-images" = {
    location              = "europe-west3"
    storage_class         = "STANDARD"
    retention_period_days = 90
    labels = {
      bucket_purpose = "raw-images"
    }
  }
  "artifacts" = {
    location           = "europe-west3"
    storage_class      = "STANDARD"
    versioning_enabled = true
    labels = {
      bucket_purpose = "artifacts"
    }
  }
  "telemetry" = {
    location      = "europe-west3"
    storage_class = "STANDARD"
    labels = {
      bucket_purpose = "telemetry"
    }
    lifecycle_rules = [
      {
        action = {
          type          = "SetStorageClass"
          storage_class = "COLDLINE"
        }
        condition = {
          age = 90
        }
      },
      {
        action = {
          type = "AbortIncompleteMultipartUpload"
        }
        condition = {
          age = 7
        }
      }
    ]
  }
  "eu-mlops-staging" = {
    location      = "EU"
    storage_class = "STANDARD"
    labels = {
      bucket_purpose = "pipeline-staging"
    }
    lifecycle_rules = [
      {
        action = {
          type = "Delete"
        }
        condition = {
          age            = 30
          matches_prefix = ["source/"]
        }
      },
      {
        action = {
          type = "AbortIncompleteMultipartUpload"
        }
        condition = {
          age = 7
        }
      }
    ]
  }
}

# Central MLflow integration configurations keyed by logical identifier (empty when disabled).
mlflow_integrations = {}
