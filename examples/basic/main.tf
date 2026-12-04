terraform {
  required_version = ">= 1.5.7"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0"
    }
  }
}

provider "google" {
  project = var.project_id
}

variable "project_id" {
  description = "Project that owns the instance"
  type        = string
}

variable "zone" {
  description = "Zone for the ZONAL instance"
  type        = string
  default     = "us-central1-a"
}

variable "network" {
  description = "VPC network the instance attaches to"
  type        = string
  default     = "default"
}

resource "google_project_service" "filestore" {
  project            = var.project_id
  service            = "file.googleapis.com"
  disable_on_destroy = false
}

module "filestore" {
  source = "../.."

  name       = "example-filestore"
  project_id = var.project_id
  location   = var.zone
  tier       = "ZONAL"
  protocol   = "NFS_V4_1"

  file_share = {
    name        = "share1"
    capacity_gb = 1024

    nfs_export_options = [
      {
        ip_ranges   = ["10.0.0.0/8"]
        access_mode = "READ_WRITE"
        squash_mode = "NO_ROOT_SQUASH"
      }
    ]
  }

  network = {
    name = var.network
  }

  snapshots = {
    before-upgrade = {
      description = "Taken before the application upgrade"
    }
  }

  labels = {
    environment = "example"
    managed-by  = "terraform"
  }

  depends_on = [google_project_service.filestore]
}

output "mount_target" {
  value = module.filestore.mount_target
}
