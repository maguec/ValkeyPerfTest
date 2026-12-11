resource "random_id" "server" {
  byte_length = 8
}

data "google_client_config" "default" {}

data "http" "valkey_auth_token" {
  count = var.enable_valkey && var.valkey_auth_mode ? 1 : 0
  url   = "https://memorystore.googleapis.com/v1/${google_memorystore_instance.valkey[0].name}/tokenAuthUsers/default/authTokens"

  request_headers = {
    Authorization = "Bearer ${data.google_client_config.default.access_token}"
  }
}

locals {
  redis_count         = var.enable_redis ? 1 : 0
  valkey_count        = var.enable_valkey ? 1 : 0
  valkey_node_transit = var.valkey_node_transit ? "SERVER_AUTHENTICATION" : "TRANSIT_ENCRYPTION_DISABLED"
  valkey_auth_mode    = var.valkey_auth_mode ? "TOKEN_AUTH" : "AUTH_DISABLED"
  valkey_zone_mode    = var.valkey_single_zone ? "SINGLE_ZONE" : "MULTI_ZONE"
  redis_ip            = var.enable_redis ? google_redis_cluster.redis[0].discovery_endpoints[0].address : "127.0.0.1"
  valkey_ip           = var.enable_valkey ? google_memorystore_instance.valkey[0].endpoints[0].connections[0].psc_auto_connection[0].ip_address : "127.0.0.1"
  valkey_token        = var.enable_valkey && var.valkey_auth_mode ? jsondecode(data.http.valkey_auth_token[0].response_body).authTokens[0].token : ""
  valkey_ca_cert      = var.enable_valkey && var.valkey_node_transit ? join("\n", flatten([for ca in google_memorystore_instance.valkey[0].managed_server_ca[0].ca_certs : ca.certificates])) : ""
  valkey_cli_command = var.enable_valkey ? join(" ", compact([
    "valkey-cli",
    "-h $GOOGLE_VALKEY_IP",
    var.valkey_mode == "CLUSTER" ? "-c" : "",
    var.valkey_auth_mode ? "-a $GOOGLE_VALKEY_TOKEN" : "",
    var.valkey_node_transit ? "--tls --cacert $GOOGLE_VALKEY_CA_CERT" : "",
  ])) : null
}

resource "google_project_service" "servicenetworking" {
  project                    = var.gcp_project_id
  service                    = "servicenetworking.googleapis.com"
  disable_dependent_services = var.disable_apis
  disable_on_destroy         = var.disable_apis
}

resource "google_project_service" "compute" {
  project                    = var.gcp_project_id
  service                    = "compute.googleapis.com"
  disable_dependent_services = var.disable_apis
  disable_on_destroy         = var.disable_apis
}

resource "google_project_service" "networkconnectivity" {
  project                    = var.gcp_project_id
  service                    = "networkconnectivity.googleapis.com"
  disable_dependent_services = var.disable_apis
  disable_on_destroy         = var.disable_apis
}
