# Bootstrap: creates the GCP project, links billing, enables APIs and creates the
# Terraform remote-state bucket. Run ONCE, before `terraform init`.
# Idempotent: safe to re-run. Uses your own gcloud login - no keys are created.

$ErrorActionPreference = 'Continue'

$ProjectId = 'prescreening-task'
$BillingId = '01B5ED-FD50F4-E18AB6'
$Region    = 'europe-west1'
$Bucket    = "$ProjectId-tfstate"
$Account   = 'nikolozjakhua@gmail.com'

$Apis = @(
  'serviceusage.googleapis.com',
  'cloudresourcemanager.googleapis.com',
  'cloudbilling.googleapis.com',
  'iam.googleapis.com',
  'iamcredentials.googleapis.com',
  'sts.googleapis.com',
  'compute.googleapis.com',
  'servicenetworking.googleapis.com',
  'sqladmin.googleapis.com',
  'secretmanager.googleapis.com',
  'run.googleapis.com',
  'artifactregistry.googleapis.com',
  'cloudbuild.googleapis.com'
)

# Locate gcloud even if it is not on PATH yet
$gcloud = (Get-Command gcloud -ErrorAction SilentlyContinue).Source
if (-not $gcloud) { $gcloud = "$env:LOCALAPPDATA\Google\Cloud SDK\google-cloud-sdk\bin\gcloud.cmd" }
if (-not (Test-Path $gcloud)) { throw 'gcloud not found' }

function Invoke-G {
  & $gcloud @args
  return $LASTEXITCODE
}

# Safety: make sure we run as the intended account
$active = (& $gcloud config get-value account 2>$null).Trim()
if ($active -ne $Account) {
  throw "Active gcloud account is '$active', expected '$Account'. Run: gcloud config set account $Account"
}

Write-Host "== Project $ProjectId =="
& $gcloud projects describe $ProjectId --format='value(projectId)' 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
  & $gcloud projects create $ProjectId --name=$ProjectId
  if ($LASTEXITCODE -ne 0) { throw 'project creation failed' }
} else {
  Write-Host 'already exists'
}

Write-Host '== Billing =='
& $gcloud billing projects link $ProjectId --billing-account=$BillingId
if ($LASTEXITCODE -ne 0) { throw 'billing link failed' }

Write-Host '== Enable APIs =='
& $gcloud services enable @Apis --project=$ProjectId
if ($LASTEXITCODE -ne 0) { throw 'enabling APIs failed' }

Write-Host "== State bucket gs://$Bucket =="
& $gcloud storage buckets describe "gs://$Bucket" --project=$ProjectId 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
  & $gcloud storage buckets create "gs://$Bucket" `
    --project=$ProjectId `
    --location=$Region `
    --uniform-bucket-level-access `
    --public-access-prevention
  if ($LASTEXITCODE -ne 0) { throw 'bucket creation failed' }
} else {
  Write-Host 'already exists'
}
& $gcloud storage buckets update "gs://$Bucket" --versioning
if ($LASTEXITCODE -ne 0) { throw 'enabling versioning failed' }

Write-Host ''
Write-Host "Done. Terraform backend: bucket = `"$Bucket`""
