# Identity used by the GitHub Actions `terraform plan` workflow (pull requests).
# Read-only on the project; it can only write the state lock file in the
# state bucket. It cannot create, change or delete any resource.
resource "google_service_account" "ci_plan" {
  account_id   = "github-ci-plan"
  display_name = "GitHub Actions - terraform plan (read-only)"
}

resource "google_project_iam_member" "ci_plan_viewer" {
  project = var.project_id
  role    = "roles/viewer"
  member  = "serviceAccount:${google_service_account.ci_plan.email}"
}

# Needed so `plan` can refresh IAM policies (getIamPolicy is not in Viewer).
resource "google_project_iam_member" "ci_plan_security_reviewer" {
  project = var.project_id
  role    = "roles/iam.securityReviewer"
  member  = "serviceAccount:${google_service_account.ci_plan.email}"
}

# Read state and write the lock object. The state bucket is created by
# bootstrap/bootstrap.ps1, so it is referenced by name here.
# Note: state contains the generated DB password, so this grant is sensitive.
resource "google_storage_bucket_iam_member" "ci_plan_state" {
  bucket = "${var.project_id}-tfstate"
  role   = "roles/storage.objectUser"
  member = "serviceAccount:${google_service_account.ci_plan.email}"
}
