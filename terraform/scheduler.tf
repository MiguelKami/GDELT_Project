resource "google_cloud_scheduler_job" "gdelt_scheduler" {
  name = "gdelt_scheduler-${var.environment}"
  description = "project scheduler"
  region = "us-central1"

  schedule = local.isdev ? "5 14 1 1 *" : "0 7,19 * * *"

  time_zone   = "America/Vancouver"

  http_target {
    http_method = "POST"

    uri = "https://workflowexecutions.googleapis.com/v1/projects/${var.project_id}/locations/${google_workflows_workflow.gdelt_pipeline.region}/workflows/${google_workflows_workflow.gdelt_pipeline.name}/executions"

    headers = {
      "Content-Type" = "application/json"
    }

    body = base64encode(jsonencode({
      argument = "{}"
    }))

    oauth_token {
      service_account_email = google_service_account.gdelt_build.email
      scope = "https://www.googleapis.com/auth/cloud-platform"
    }
  }
  
}