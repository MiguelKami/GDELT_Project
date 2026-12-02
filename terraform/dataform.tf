# Provision the Google managed Dataform identity

resource "google_project_service_identity" "dataform" {
  provider = google-beta
  project  = var.project_id
  service  = "dataform.googleapis.com"

  depends_on = [
    google_project_service.services["dataform.googleapis.com"]
  ]
}

# Create the Dataform repository

resource "google_dataform_repository" "gdelt" {
  project      = var.project_id
  region       = "us-central1"

  name         = "gdelt-dataform-${var.environment}"
  display_name = "GDELT Dataform ${var.environment}"

  service_account = google_service_account.dataform_runner.email

  labels = {
    environment = var.environment
    project     = "gdelt"
  }

  depends_on = [
    google_project_service.services["dataform.googleapis.com"],
    google_service_account_iam_member.dataform_agent,
    google_service_account_iam_member.dataform_deployer,
    google_project_iam_member.dataform_job_user,
    google_bigquery_dataset_iam_member.dataform_raw_reader,
    google_bigquery_dataset_iam_member.dataform_prep_writer
  ]
}