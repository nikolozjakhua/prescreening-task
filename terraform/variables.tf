variable "project_id" {
  description = "GCP project that hosts all resources."
  type        = string
  default     = "prescreening-task"
}

variable "image" {
  description = "Full container image reference, tagged with the short git SHA."
  type        = string
}

variable "region" {
  description = "GCP region for all regional resources."
  type        = string
  default     = "europe-west1"
}
