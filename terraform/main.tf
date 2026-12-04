
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "= 8.12.0"
    }

    google-beta = {
      source  = "hashicorp/google-beta"
      version = "= 7.46.2"
    }
  }

  backend "gcs" {}
}

variable "project_id" {
  type = string
}

variable "environment" {
  type = string
}

provider "google" {
  project = var.project_id
  region  = "us-central1"
}

provider "google-beta" {
  project = var.project_id
  region  = "us-central1"
}

output "environment" {
  value = var.environment
}
