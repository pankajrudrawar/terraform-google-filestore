################################################################################
# Filestore instance
################################################################################

resource "google_filestore_instance" "this" {
  count = var.create ? 1 : 0

  name        = var.name
  project     = var.project_id
  location    = var.location
  tier        = var.tier
  description = var.description
  protocol    = var.protocol
  labels      = var.labels

  kms_key_name                = var.kms_key_name
  deletion_protection_enabled = var.deletion_protection_enabled
  deletion_protection_reason  = var.deletion_protection_reason

  file_shares {
    name        = var.file_share.name
    capacity_gb = var.file_share.capacity_gb

    dynamic "nfs_export_options" {
      for_each = var.file_share.nfs_export_options

      content {
        ip_ranges   = nfs_export_options.value.ip_ranges
        access_mode = nfs_export_options.value.access_mode
        squash_mode = nfs_export_options.value.squash_mode
        anon_uid    = nfs_export_options.value.anon_uid
        anon_gid    = nfs_export_options.value.anon_gid
      }
    }
  }

  networks {
    network           = var.network.name
    modes             = var.network.modes
    connect_mode      = var.network.connect_mode
    reserved_ip_range = var.network.reserved_ip_range
  }

  lifecycle {
    precondition {
      condition     = var.protocol != "NFS_V4_1" || contains(["HIGH_SCALE_SSD", "ZONAL", "REGIONAL", "ENTERPRISE"], var.tier)
      error_message = "NFS_V4_1 needs the HIGH_SCALE_SSD, ZONAL, REGIONAL or ENTERPRISE tier."
    }

    precondition {
      condition     = var.network.connect_mode != "PRIVATE_SERVICE_ACCESS" || var.network.reserved_ip_range != null
      error_message = "connect_mode PRIVATE_SERVICE_ACCESS needs reserved_ip_range, the name of an allocated private services range."
    }

    precondition {
      condition     = var.deletion_protection_reason == null || var.deletion_protection_enabled
      error_message = "deletion_protection_reason only applies when deletion_protection_enabled is true."
    }

    precondition {
      condition = alltrue([
        for o in var.file_share.nfs_export_options :
        (o.anon_uid == null && o.anon_gid == null) || o.squash_mode == "ROOT_SQUASH"
      ])
      error_message = "anon_uid and anon_gid can only be set when squash_mode is ROOT_SQUASH."
    }
  }
}

################################################################################
# Snapshots
################################################################################

resource "google_filestore_snapshot" "this" {
  for_each = var.create ? var.snapshots : {}

  name        = each.key
  project     = var.project_id
  instance    = google_filestore_instance.this[0].name
  location    = var.location
  description = each.value.description
  labels      = each.value.labels

  lifecycle {
    precondition {
      condition     = contains(["ZONAL", "REGIONAL", "ENTERPRISE"], var.tier)
      error_message = "Snapshots are supported on ZONAL, REGIONAL and ENTERPRISE instances."
    }
  }
}
