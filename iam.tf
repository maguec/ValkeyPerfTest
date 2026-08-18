resource "google_service_account" "lab_service_account" {
  project      = var.gcp_project_id
  account_id   = "account-${random_id.server.hex}"
  display_name = "Service Account ${random_id.server.hex}"
}

# REPLACE your google_project_iam_binding with this:
resource "google_project_iam_member" "ai_member" {
  project = var.gcp_project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.lab_service_account.email}"
}
