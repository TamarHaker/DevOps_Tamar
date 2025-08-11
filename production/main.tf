terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 4.0"
    }
  }
}

provider "google" {
  credentials = file("../service-account-key.json")
  project     = var.project_id
  region      = var.region
}

module "mig" {
  source = "../modules/mig-module"
  
  environment   = "prod"
  name_prefix   = var.name_prefix
  region        = var.region
  machine_type  = var.machine_type
  min_replicas  = var.min_replicas
  max_replicas  = var.max_replicas
  preemptible   = var.preemptible
}
