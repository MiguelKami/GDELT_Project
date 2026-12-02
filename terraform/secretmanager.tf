resource "google_secret_manager_secret" "api_gdelt" {

    secret_id = "api_gdelt_${var.environment}"

    replication {
        auto {}
    }

    depends_on = [
        google_project_service.services
    ]
}

resource "google_secret_manager_secret" "dataform_git" {
  project   = var.project_id
  secret_id = "dataform-github-${var.environment}"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_iam_member" "dataform_git_access" {
  project   = var.project_id
  secret_id = google_secret_manager_secret.dataform_git.secret_id

  role = "roles/secretmanager.secretAccessor"

  member = "serviceAccount:${google_project_service_identity.dataform.email}"
}
