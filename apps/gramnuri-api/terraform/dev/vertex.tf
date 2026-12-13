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

# No key here: google_service_account_key would keep the private key in
# Terraform state. The cluster is a homelab, not GKE, so the app does need a
# key. Create it with gcloud, piped straight into the app secret as
# VERTEX_AI_CREDENTIALS_JSON (gramnuri specs/2026-12-13-vertex-ai-backend.md):
#   gcloud iam service-accounts keys create /dev/stdout \
#     --iam-account=gramnuri-api-vertex@<project>.iam.gserviceaccount.com \
#     | <gramnuri>/scripts/set-secret-key.sh <env> api VERTEX_AI_CREDENTIALS_JSON
