output "vm_ssh_command" {
  value = "gcloud compute ssh --zone ${var.gcp_zone} vm-${random_id.server.hex} --project ${var.gcp_project_id}"
}

output "valkey" {
  value = local.valkey_ip
}

output "valkey_token" {
  value     = local.valkey_token != "" ? local.valkey_token : null
  sensitive = true
}

output "valkey_cli_command" {
  value = local.valkey_cli_command
}

output "redis" {
  value = local.redis_ip
}

output "url" {
  value = "http://${google_compute_address.static.address}:8080"
}
