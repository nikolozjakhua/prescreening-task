# Database password: value generated in database.tf and stored here.
resource "google_secret_manager_secret" "db_password" {
  secret_id = "db-password"

  replication {
    user_managed {
      replicas {
        location = var.region # keep payment-related data in the EU region
      }
    }
  }
}

resource "google_secret_manager_secret_version" "db_password" {
  secret      = google_secret_manager_secret.db_password.id
  secret_data = random_password.db.result
}

# Third-party API token: only the container is managed by Terraform.
# The value is added out-of-band (gcloud secrets versions add) so it never
# appears in code or in Terraform state.
resource "google_secret_manager_secret" "api_token" {
  secret_id = "third-party-api-token"

  replication {
    user_managed {
      replicas {
        location = var.region
      }
    }
  }
}
