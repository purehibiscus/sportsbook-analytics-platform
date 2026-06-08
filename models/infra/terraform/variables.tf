variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "europe-west2"
}

variable "credentials_file" {
  description = "Path to service account key"
  type        = string
}

variable "dataset_names" {
  description = "BigQuery datasets"
  type        = list(string)
  default = [
    "betting_dw_dev",
    "betting_dw_staging",
    "betting_dw_prod"
  ]
}