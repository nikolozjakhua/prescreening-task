variable "project_id" {
  description = "GCP project that hosts all resources."
  type        = string
  default     = "prescreening-task"
}

variable "candidate" {
  description = "Full name returned by /health."
  type        = string
  default     = "Nikoloz Jakhua"
}

variable "image" {
  description = "Full container image reference, tagged with the short git SHA."
  type        = string
}

variable "commit_sha" {
  description = "Short git SHA of the deployed commit, returned by /health."
  type        = string
}

variable "region" {
  description = "GCP region for all regional resources."
  type        = string
  default     = "europe-west1"
}
