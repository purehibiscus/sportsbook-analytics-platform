resource "google_project_iam_member" "dbt_bigquery_user" {
  project = var.project_id
  role    = "roles/bigquery.dataEditor"
  member  = "serviceAccount:service_account_email = dbt-service-account@euphoric-bazaar-492005-m8.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "dbt_job_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:service_account_email = dbt-service-account@euphoric-bazaar-492005-m8.iam.gserviceaccount.com"
}