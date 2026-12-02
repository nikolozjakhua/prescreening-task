terraform {
  backend "gcs" {
    bucket = "prescreening-task-tfstate"
    prefix = "terraform/state"
  }
}
