# Vertex AI access for gramnuri-api's Gemini calls (image generation and prompt
# moderation). The Gemini API bills from a prepaid AI Studio balance; Vertex AI
# bills this project's Cloud Billing account after use, at the same prices on
# the global endpoint. See gramnuri specs/2026-12-13-vertex-ai-backend.md.

resource "google_project_service" "aiplatform" {
  service            = "aiplatform.googleapis.com"
  disable_on_destroy = false
}

resource "google_service_account" "vertex" {
  account_id   = "gramnuri-api-vertex"
  display_name = "gramnuri-api Vertex AI"
  description  = "Calls Gemini models on Vertex AI for gramnuri-api"
}

resource "google_project_iam_member" "vertex_user" {
  project = var.gcp_project_id
  role    = "roles/aiplatform.user"
  member  = "serviceAccount:${google_service_account.vertex.email}"
}

# The cluster is a homelab, not GKE, so a key is used, as for ESO
# (infrastructure/terraform/gcp.tf). Terraform does not write it into Secret
# Manager; copy it into the app secret as VERTEX_AI_CREDENTIALS_JSON:
#   terraform output -raw vertex_credentials_json \
#     | <gramnuri>/scripts/set-secret-key.sh <env> api VERTEX_AI_CREDENTIALS_JSON
# Rotate with: terraform apply -replace=google_service_account_key.vertex
resource "google_service_account_key" "vertex" {
  service_account_id = google_service_account.vertex.name

  depends_on = [google_project_service.aiplatform]
}

output "vertex_credentials_json" {
  description = "Service account key for VERTEX_AI_CREDENTIALS_JSON in the gramnuri-api secret"
  value       = base64decode(google_service_account_key.vertex.private_key)
  sensitive   = true
}
