# terraform-google-filestore

Terraform module for Google Cloud Filestore: NFS file shares on the Zonal, Regional and Enterprise tiers with export options, snapshots, customer-managed keys and private services access.

[![Validate](https://github.com/pankajrudrawar/terraform-google-filestore/actions/workflows/validate.yml/badge.svg)](https://github.com/pankajrudrawar/terraform-google-filestore/actions/workflows/validate.yml)
[![Terraform Registry](https://img.shields.io/badge/registry-pankajrudrawar%2Ffilestore%2Fgoogle-7B42BC?logo=terraform&logoColor=white)](https://registry.terraform.io/modules/pankajrudrawar/filestore/google)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
![Terraform](https://img.shields.io/badge/terraform-%E2%89%A5%201.5.7-7B42BC?logo=terraform&logoColor=white)
![Google Cloud](https://img.shields.io/badge/Google_Cloud-module-4285F4)

## Features

- All Filestore tiers, with NFSv3 or NFSv4.1 where the tier allows it
- NFS export options with IP ranges, access mode and root squash
- Snapshots defined as a map, for the tiers that support them
- Direct peering or private services access, with a check that a reserved range is named
- Customer-managed encryption key (CMEK) and deletion protection
- Plan-time checks for protocol, tier, snapshot and squash settings
- A ready-to-use `mount_target` output

## Usage

```hcl
module "filestore" {
  source  = "pankajrudrawar/filestore/google"
  version = "~> 0.1"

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
```

A complete, runnable configuration is in [`examples/basic`](examples/basic).

## Notes

- Zonal, Basic and High Scale instances take a zone for `location`. Regional and Enterprise instances take a region.
- Valid `capacity_gb` values depend on the tier. See the Filestore documentation for the current ranges and increments.
- Mount from a client: `sudo mount -t nfs <mount_target> /mnt/filestore`. Use `-o vers=4.1` with NFS_V4_1 instances.
- The Filestore API (`file.googleapis.com`) must be enabled in the project. The example enables it.

## Module reference

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.7 |
| google | >= 6.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| create | Controls whether any resources are created by this module | `bool` | `true` | no |
| name | Name of the Filestore instance | `string` | n/a | yes |
| project_id | Project that owns the instance. Uses the provider project when null | `string` | `null` | no |
| location | Zone for BASIC, HIGH_SCALE_SSD and ZONAL instances, for example `us-central1-a`. Region for REGIONAL and ENTERPRISE instances, for example `us-central1` | `string` | n/a | yes |
| tier | Service tier: BASIC_HDD, BASIC_SSD, HIGH_SCALE_SSD, ZONAL, REGIONAL or ENTERPRISE | `string` | `"ZONAL"` | no |
| description | Description of the instance | `string` | `null` | no |
| protocol | NFS_V3 or NFS_V4_1. NFS_V4_1 needs the HIGH_SCALE_SSD, ZONAL, REGIONAL or ENTERPRISE tier | `string` | `"NFS_V3"` | no |
| file_share | The single file share on the instance. `capacity_gb` limits depend on the tier. See the Filestore documentation | `object` | n/a | yes |
| network | VPC network the instance attaches to. Set `connect_mode` to PRIVATE_SERVICE_ACCESS and name a reserved range when the network uses private services access | `object` | n/a | yes |
| kms_key_name | Cloud KMS key for customer-managed encryption, in the form `projects/P/locations/L/keyRings/R/cryptoKeys/K`. Google-managed keys are used when null | `string` | `null` | no |
| deletion_protection_enabled | Block deletion of the instance until protection is switched off | `bool` | `false` | no |
| deletion_protection_reason | Why deletion protection is on | `string` | `null` | no |
| snapshots | Map of snapshots keyed by snapshot name. Supported on ZONAL, REGIONAL and ENTERPRISE instances | `map(object)` | `{}` | no |
| labels | Labels applied to the instance | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| id | ID of the instance, in the form `projects/P/locations/L/instances/NAME` |
| name | Name of the instance |
| ip_addresses | IP addresses assigned to the instance |
| file_share_name | Name of the file share |
| mount_target | Value to pass to `mount`, in the form `IP:/share` |
| snapshot_ids | Map of snapshot IDs keyed by snapshot name |
<!-- END_TF_DOCS -->

## Contributing

Issues and pull requests are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first, and ask questions in [Discussions](https://github.com/pankajrudrawar/terraform-google-filestore/discussions). Run `pre-commit run -a` before opening a pull request. It formats the code, validates it, runs TFLint and refreshes the reference tables above with terraform-docs.

Security problems should be reported privately. See [SECURITY.md](SECURITY.md).

## License

Apache 2.0. See [LICENSE](LICENSE).
