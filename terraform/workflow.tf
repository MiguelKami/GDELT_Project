resource "google_workflows_workflow" "gdelt_pipeline" {
  name        = "gdelt-pipeline-${var.environment}"
  region      = "us-central1"
  description = "Orchestrates GDELT ingestion"

  service_account    = google_service_account.gdelt_build.id
  deletion_protection = false

  user_env_vars = {
    FUNCTION_URL = google_cloudfunctions2_function.gdelt_ingestion.service_config[0].uri
  }


  source_contents = templatefile(
    "${path.module}/yml/gdelt_ingestion.yml",
    {
      cf            = google_cloudfunctions2_function.gdelt_ingestion.service_config[0].uri
      dataform_repo = google_dataform_repository.gdelt.id
      git_branch    = var.environment
    }
  )
  

  depends_on = [
    google_project_service.services,
    google_cloud_run_service_iam_member.workflow_invoker,
    google_project_iam_member.workflow_dataform_editor,
    google_service_account_iam_member.workflow_dataform_runner_user
  ]

}
