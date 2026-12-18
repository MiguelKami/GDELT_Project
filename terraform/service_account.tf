
resource "google_service_account" "gdelt_build" {
  project      = var.project_id
  account_id   = "gdelt-build-${var.environment}"
  display_name = "GDELT Build"
}

resource "google_storage_bucket_iam_member" "runtime_creator" {
  bucket = google_storage_bucket.raw.name
  role   = "roles/storage.objectCreator"
  member = "serviceAccount:${google_service_account.gdelt_build.email}"
}

resource "google_storage_bucket_iam_member" "runtime_viewer" {
  bucket = google_storage_bucket.raw.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.gdelt_build.email}"
}

resource "google_service_account_iam_member" "github_runtime_user" {
  service_account_id = google_service_account.gdelt_build.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:gdelt-project@${var.project_id}.iam.gserviceaccount.com"
}

resource "google_project_iam_member" "gdelt_build_permissions" {
  for_each = toset([
    "roles/logging.logWriter",
    "roles/storage.objectViewer",
    "roles/artifactregistry.writer"
  ])

  project = var.project_id
  role    = each.value

  member = "serviceAccount:${google_service_account.gdelt_build.email}"
}

resource "google_cloud_run_service_iam_member" "workflow_invoker" {
  project  = var.project_id
  location = google_cloudfunctions2_function.gdelt_ingestion.location
  service  = google_cloudfunctions2_function.gdelt_ingestion.name

  role   = "roles/run.invoker"
  member = "serviceAccount:${google_service_account.gdelt_build.email}"
}

# Service account for Dataform execution

resource "google_service_account" "dataform_runner" {
  project      = var.project_id
  account_id   = "gdelt-dataform-${var.environment}"
  display_name = "GDELT Dataform Runtime"
}

# Allow Dataform to use its runtime service account

resource "google_service_account_iam_member" "dataform_agent" {
  for_each = toset([
    "roles/iam.serviceAccountUser",
    "roles/iam.serviceAccountTokenCreator"
  ])

  service_account_id = google_service_account.dataform_runner.name
  role               = each.value
  member             = "serviceAccount:${google_project_service_identity.dataform.email}"
}

# BigQuery job execution permission

resource "google_project_iam_member" "dataform_job_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"

  member = "serviceAccount:${google_service_account.dataform_runner.email}"
}

# Read external tables in the raw dataset

resource "google_bigquery_dataset_iam_member" "dataform_raw_reader" {
  dataset_id = google_bigquery_dataset.raw.dataset_id
  role       = "roles/bigquery.dataViewer"

  member = "serviceAccount:${google_service_account.dataform_runner.email}"
}

# Write native tables in the preparation dataset

resource "google_bigquery_dataset_iam_member" "dataform_prep_writer" {
  dataset_id = google_bigquery_dataset.prep.dataset_id
  role       = "roles/bigquery.dataEditor"

  member = "serviceAccount:${google_service_account.dataform_runner.email}"
}

# Allow the existing Terraform deployment identity
# to attach the Dataform service account

resource "google_service_account_iam_member" "dataform_deployer" {
  service_account_id = google_service_account.dataform_runner.name
  role               = "roles/iam.serviceAccountUser"

  member = "serviceAccount:gdelt-project@${var.project_id}.iam.gserviceaccount.com"
}

resource "google_storage_bucket_iam_member" "dataform_storage_reader" {
  bucket = google_storage_bucket.raw.name
  role   = "roles/storage.objectViewer"

  member = "serviceAccount:${google_service_account.dataform_runner.email}"
}


resource "google_project_iam_member" "workflow_dataform_editor" {
  project = var.project_id
  role    = "roles/dataform.editor"

  member = "serviceAccount:${google_service_account.gdelt_build.email}"
}

resource "google_service_account_iam_member" "workflow_dataform_runner_user" {
  service_account_id = google_service_account.dataform_runner.name

  role = "roles/iam.serviceAccountUser"

  member = "serviceAccount:${google_service_account.gdelt_build.email}"
}


removed {
  from = google_service_account_iam_member.github_build_user

  lifecycle {
    destroy = false
  }
}


