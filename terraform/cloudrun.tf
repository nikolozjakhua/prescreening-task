resource "google_cloud_run_v2_service" "app" {
  name     = "api"
  location = var.region
  ingress  = "INGRESS_TRAFFIC_ALL"

  # PoC: allow `terraform destroy` for teardown. Set to true in production.
  deletion_protection = false

  template {
    service_account = google_service_account.app.email

    scaling {
      min_instance_count = 0
      max_instance_count = 2
    }

    # Direct VPC egress: reaches Cloud SQL's private IP, no connector VM needed.
    vpc_access {
      egress = "PRIVATE_RANGES_ONLY"
      network_interfaces {
        network    = data.google_compute_network.default.name
        subnetwork = data.google_compute_subnetwork.default.name
      }
    }

    containers {
      image = var.image

      resources {
        limits = {
          cpu    = "1"
          memory = "512Mi"
        }
      }

      env {
        name  = "PROJECT_ID"
        value = var.project_id
      }
      env {
        name  = "REGION"
        value = var.region
      }
      env {
        name  = "CANDIDATE"
        value = var.candidate
      }
      env {
        name  = "COMMIT_SHA"
        value = var.commit_sha
      }
      env {
        name  = "DB_HOST"
        value = google_sql_database_instance.main.private_ip_address
      }
      # Secrets are NOT injected as env vars: the app reads them from
      # Secret Manager at request time using its own service account.
    }
  }

  depends_on = [
    google_secret_manager_secret_iam_member.app_db_password,
    google_secret_manager_secret_iam_member.app_api_token,
  ]

  # The API echoes back a service-level `scaling` block with zero values that
  # we do not set; ignoring it avoids a perpetual no-op diff.
  # Instance scaling (0-2) in `template` is still managed.
  lifecycle {
    ignore_changes = [scaling]
  }
}

# Public by design: /health must be reachable on a public URL.
resource "google_cloud_run_v2_service_iam_member" "public" {
  name     = google_cloud_run_v2_service.app.name
  location = google_cloud_run_v2_service.app.location
  role     = "roles/run.invoker"
  member   = "allUsers"
}
