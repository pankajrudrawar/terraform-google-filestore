output "id" {
  description = "ID of the instance, in the form `projects/P/locations/L/instances/NAME`"
  value       = try(google_filestore_instance.this[0].id, null)
}

output "name" {
  description = "Name of the instance"
  value       = try(google_filestore_instance.this[0].name, null)
}

output "ip_addresses" {
  description = "IP addresses assigned to the instance"
  value       = try(google_filestore_instance.this[0].networks[0].ip_addresses, [])
}

output "file_share_name" {
  description = "Name of the file share"
  value       = try(google_filestore_instance.this[0].file_shares[0].name, null)
}

output "mount_target" {
  description = "Value to pass to `mount`, in the form `IP:/share`"
  value = try(
    "${google_filestore_instance.this[0].networks[0].ip_addresses[0]}:/${google_filestore_instance.this[0].file_shares[0].name}",
    null
  )
}

output "snapshot_ids" {
  description = "Map of snapshot IDs keyed by snapshot name"
  value       = { for k, v in google_filestore_snapshot.this : k => v.id }
}
