# Bootstrap

Terraform cannot create the bucket that stores its own state, and it needs a
project and enabled APIs before it can create anything. `bootstrap.ps1` covers
these few one-time steps with `gcloud`, so nothing is created by hand in the
console. Everything else lives in Terraform.

## What it does

1. Creates project `prescreening-task` (no organization).
2. Links it to the billing account.
3. Enables the APIs Terraform needs (IAM, Compute, Service Networking,
   Cloud SQL, Secret Manager, Cloud Run, Artifact Registry, Cloud Build, ...).
4. Creates the state bucket `prescreening-task-tfstate` in `europe-west1`
   with versioning, uniform bucket-level access and public access prevention.

## Run

```powershell
gcloud auth login                      # as nikolozjakhua@gmail.com
gcloud auth application-default login  # credentials for Terraform, no key file
./bootstrap/bootstrap.ps1
```

The script refuses to run under any account other than the expected one and is
safe to re-run.

## Notes

- No long-lived credentials are created or stored.
- The billing account ID is not a secret.
- Not covered here (done later in Terraform): the app's service account, VPC,
  Cloud SQL, secrets, Cloud Run and the reviewer's Viewer access.
