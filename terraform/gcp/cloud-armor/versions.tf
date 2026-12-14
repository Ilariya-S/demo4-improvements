terraform {
  required_version = ">= 1.10"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }

  backend "gcs" {
    bucket = "demo4-cinemabooking-tfstate-gcp"
    prefix = "demo4/gcp/cloud-armor"
  }
}

provider "google" {
  project = var.project_id
}
