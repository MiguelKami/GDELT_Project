
terraform {
  required_providers {
      google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 7.0"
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

provider "google-beta" {
  project = var.project_id
  region  = "us-central1"
}

output "environment" {
  value = var.environment
}
