# Open the URL with /health appended. The root path returns 404.
output "service_url" {
  description = "Public URL of the API (GET /health)."
  value       = google_cloud_run_v2_service.app.uri
}

output "registry_path" {
  description = "Docker repository path for images."
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.app.repository_id}"
}
