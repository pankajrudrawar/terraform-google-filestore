variable "create" {
  description = "Controls whether any resources are created by this module"
  type        = bool
  default     = true
}

variable "name" {
  description = "Name of the Filestore instance"
  type        = string
}

variable "project_id" {
  description = "Project that owns the instance. Uses the provider project when null"
  type        = string
  default     = null
}

variable "location" {
  description = "Zone for BASIC, HIGH_SCALE_SSD and ZONAL instances, for example `us-central1-a`. Region for REGIONAL and ENTERPRISE instances, for example `us-central1`"
  type        = string
}

variable "tier" {
  description = "Service tier: BASIC_HDD, BASIC_SSD, HIGH_SCALE_SSD, ZONAL, REGIONAL or ENTERPRISE"
  type        = string
  default     = "ZONAL"

  validation {
    condition     = contains(["BASIC_HDD", "BASIC_SSD", "HIGH_SCALE_SSD", "ZONAL", "REGIONAL", "ENTERPRISE"], var.tier)
    error_message = "tier must be BASIC_HDD, BASIC_SSD, HIGH_SCALE_SSD, ZONAL, REGIONAL or ENTERPRISE."
  }
}

variable "description" {
  description = "Description of the instance"
  type        = string
  default     = null
}

variable "protocol" {
  description = "NFS_V3 or NFS_V4_1. NFS_V4_1 needs the HIGH_SCALE_SSD, ZONAL, REGIONAL or ENTERPRISE tier"
  type        = string
  default     = "NFS_V3"

  validation {
    condition     = contains(["NFS_V3", "NFS_V4_1"], var.protocol)
    error_message = "protocol must be NFS_V3 or NFS_V4_1."
  }
}

variable "file_share" {
  description = "The single file share on the instance. `capacity_gb` limits depend on the tier. See the Filestore documentation"
  type = object({
    name        = string
    capacity_gb = number
    nfs_export_options = optional(list(object({
      ip_ranges   = list(string)
      access_mode = optional(string, "READ_WRITE")
      squash_mode = optional(string, "NO_ROOT_SQUASH")
      anon_uid    = optional(number)
      anon_gid    = optional(number)
    })), [])
  })

  validation {
    condition     = length(var.file_share.name) <= 16
    error_message = "The file share name must be 16 characters or fewer."
  }
}

variable "network" {
  description = "VPC network the instance attaches to. Set `connect_mode` to PRIVATE_SERVICE_ACCESS and name a reserved range when the network uses private services access"
  type = object({
    name              = string
    modes             = optional(list(string), ["MODE_IPV4"])
    connect_mode      = optional(string, "DIRECT_PEERING")
    reserved_ip_range = optional(string)
  })
}

variable "kms_key_name" {
  description = "Cloud KMS key for customer-managed encryption, in the form `projects/P/locations/L/keyRings/R/cryptoKeys/K`. Google-managed keys are used when null"
  type        = string
  default     = null
}

variable "deletion_protection_enabled" {
  description = "Block deletion of the instance until protection is switched off"
  type        = bool
  default     = false
}

variable "deletion_protection_reason" {
  description = "Why deletion protection is on"
  type        = string
  default     = null
}

variable "snapshots" {
  description = "Map of snapshots keyed by snapshot name. Supported on ZONAL, REGIONAL and ENTERPRISE instances"
  type = map(object({
    description = optional(string)
    labels      = optional(map(string), {})
  }))
  default = {}
}

variable "labels" {
  description = "Labels applied to the instance"
  type        = map(string)
  default     = {}
}
