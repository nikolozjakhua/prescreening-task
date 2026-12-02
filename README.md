# Prescreening task - GCP proof of concept

A small API on **Cloud Run**. It talks to **Cloud SQL (Postgres)** over a private IP and reads its secrets from **Secret Manager**. Everything is Terraform, and the state is in a GCS bucket.

Live: `https://api-x5o5qkt5zq-ew.a.run.app/health` (project `prescreening-task`, region `europe-west1`)

Open the full URL **with `/health`**. The root URL (`/`) has no page and returns 404. The first call after a quiet period can take a few seconds, because Cloud Run scales to zero.

## How it fits together

```
Internet --HTTPS--> Cloud Run "api" (service account: app-runtime)
                      | Direct VPC egress (default VPC, private traffic only)
                      v
                    Cloud SQL Postgres 15 - private IP only, TLS required
   Secret Manager: db-password, third-party-api-token  (app reads them on each request)
   Artifact Registry (image)     GCS bucket (Terraform state)
```

On every call, `GET /health` runs a real `SELECT 1` and reads both secrets. `db` and `secret` say `"ok"` only if those calls worked. If not, they say `"error"` and the status is 503.

## Why I chose this

- **Cloud Run, not GKE or a VM.** It is one stateless HTTP container. Cloud Run needs no cluster and no servers to patch. It scales to zero, so idle cost is almost nothing. Direct VPC egress reaches the private database without extra parts. GKE would be too much work for one service.
- **No public IP on the database.** Nobody on the internet can reach it.
- **Secrets.** Terraform creates the DB password and stores it in Secret Manager. I added the API token by hand with `gcloud`, so it is never in the code or the state. The app reads both with its own service account. That account can read only those two secrets.
- **Default VPC.** The customer asked for it. See ASSUMPTIONS.md for the risks.
- **No keys in the repo.** The plan workflow uses a read-only service-account key kept in a GitHub secret (the customer's way). I would prefer Workload Identity Federation.

## How to run it

```powershell
gcloud auth login; gcloud auth application-default login
./bootstrap/bootstrap.ps1                       # project, billing, APIs, state bucket
cd terraform; terraform init
terraform apply -target=google_artifact_registry_repository.app -var image=x -var commit_sha=x
gcloud builds submit ../app --region=europe-west1 --tag europe-west1-docker.pkg.dev/prescreening-task/app/api:<short-sha>
terraform plan -var image=<that image> -var commit_sha=<short-sha>   # then apply
```
CI: `.github/workflows/terraform-plan.yml` runs `terraform plan` on pull requests and posts the result as a comment. It needs the `GCP_SA_KEY` secret.

## Time spent

1.5 hours

## What is missing, and what I would do with more time

- **No build-and-deploy workflow.** I built the first image by hand with `gcloud builds submit`. I would add a workflow that builds on `main`, tags with the short SHA and deploys. It would use its own, narrower service account.
- **Roll-back pipeline** so a bad deploy can be undone by redeploying the previous image tag.
- **Database migrations for developers** - I would run them as a Cloud Run Job inside the VPC, so the database never needs a public IP. Not built yet.
- **Replace the key with Workload Identity Federation**, so there is no key at all.
- **Harden for production.** HA database and a replica in another region, deletion protection on, a load balancer in front of Cloud Run, remove the open SSH and RDP rules, add alerts, and pin the GitHub Actions to a commit SHA.
- **Creating terraform modules for the stack** - so I can deploy the same stack to other regions, for example for US customers.

