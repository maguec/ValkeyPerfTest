variable "gcp_project_id" {
  type        = string
  description = "The GCP project ID to apply this config to."
}

variable "gcp_zone" {
  type        = string
  description = "The GCP zone to apply this config to."
}

variable "disable_apis" {
  type        = bool
  description = "Do we disable apis when we are done"
  default     = false
}

# You can search using
# gcloud compute images list --sort-by creationTimestamp --project ubuntu-os-cloud  --no-standard-images

variable "instance_family" {
  type    = string
  default = "ubuntu-2404-lts-amd64"
}
variable "instance_project_id" {
  type    = string
  default = "ubuntu-os-cloud"
}

variable "machine_type" {
  type    = string
  default = "n2-standard-32"
}

# You can disable or enable a platform here for other uses

variable "enable_redis" {
  type    = bool
  default = true
}

variable "enable_valkey" {
  type    = bool
  default = true
}

variable "cluster_nodes" {
  description = "The number of nodes in each cluster"
  type        = number
  default     = 3
}

variable "replica_count" {
  description = "The number of replicas in each cluster"
  type        = number
  default     = 0
}

variable "valkey_version" {
  description = "The version of valkey to use"
  type        = string
  default     = "VALKEY_9_1"
}

variable "valkey_mode" {
  description = "Enable or disable CLUSTER mode - default is enabled"
  type        = string
  default     = "CLUSTER"
}

variable "valkey_node_type" {
  description = "The size of valkey nodes to use"
  type        = string
  default     = "STANDARD_SMALL"
}

variable "valkey_node_transit" {
  description = "Enable or disable TLS for the Valkey cluster"
  type        = bool
  default     = false
}

variable "valkey_auth_mode" {
  description = "Enable or disable token AUTH for the Valkey cluster"
  type        = bool
  default     = false
}

variable "valkey_single_zone" {
  description = "Deploy Valkey in SINGLE_ZONE (true) or MULTI_ZONE (false)"
  type        = bool
  default     = true
}

variable "valkey_enable_rdb" {
  description = "Enable or disable RDB persistence for the Valkey cluster"
  type        = bool
  default     = true
}

variable "valkey_enable_maintenance" {
  description = "Enable or disable the weekly maintenance policy for the Valkey cluster"
  type        = bool
  default     = true
}
