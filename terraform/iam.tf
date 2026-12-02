# The application's own identity (used by Cloud Run at runtime).
resource "google_service_account" "app" {
  account_id   = "app-runtime"
  display_name = "Application runtime identity"
}

# Least privilege: read only these two secrets, nothing project-wide.
resource "google_secret_manager_secret_iam_member" "app_db_password" {
  secret_id = google_secret_manager_secret.db_password.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.app.email}"
}

resource "google_secret_manager_secret_iam_member" "app_api_token" {
  secret_id = google_secret_manager_secret.api_token.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.app.email}"
}

# Read-only access for the reviewers (project-level Viewer).
resource "google_project_iam_member" "reviewer_viewer" {
  project = var.project_id
  role    = "roles/viewer"
  member  = "group:gcp-devops@comm-it.cloud"
}

# No roles/cloudsql.client: the app connects over private IP with a password,
# so it never calls the Cloud SQL Admin API.
