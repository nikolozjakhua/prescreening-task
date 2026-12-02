# Per the customer's request, everything lives in the existing default VPC.
# We only read it; Terraform does not own or modify it.
data "google_compute_network" "default" {
  name = "default"
}

# Default subnet in our region. Cloud Run will use it for Direct VPC egress
# to reach Cloud SQL privately.
data "google_compute_subnetwork" "default" {
  name   = "default"
  region = var.region
}

# Range reserved for Google-managed services (Cloud SQL private IP).
# No address given: GCP picks a free range that does not overlap the
# auto-mode subnets.
resource "google_compute_global_address" "private_service_range" {
  name          = "private-service-range"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 20
  network       = data.google_compute_network.default.id
}

# Private service access: peers the VPC with Google's service network so
# Cloud SQL can have a private IP only (no public route).
resource "google_service_networking_connection" "private_service_access" {
  network                 = data.google_compute_network.default.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_service_range.name]
}
