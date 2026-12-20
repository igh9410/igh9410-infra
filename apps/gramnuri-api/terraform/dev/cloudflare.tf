provider "cloudflare" {
  email   = var.cloudflare_email
  api_key = var.cloudflare_api_key
}

resource "cloudflare_dns_record" "dev_api" {
  zone_id = var.cloudflare_zone_id
  name    = "dev-api.landskipifyai.com"
  content = "ff8eab80-66b1-44ec-a485-94558ae3dc39.cfargotunnel.com"
  type    = "CNAME"
  ttl     = 1    # Auto TTL
  proxied = true # Set to false if you don't want to use Cloudflare's proxy
}



resource "cloudflare_r2_bucket" "gramnuri_r2_bucket" {
  account_id    = var.cloudflare_account_id
  name          = "dev-gramnuri-bucket"
  location      = "APAC"
  storage_class = "Standard"
}

resource "cloudflare_r2_bucket" "gramnuri_static_bucket" {
  account_id    = var.cloudflare_account_id
  name          = "gramnuri-static-bucket"
  location      = "APAC"
  storage_class = "Standard"
}

# CORS for browser uploads to presigned PUT URLs and image reads.
# dev.rl3drenders.com and localhost:3002 are the RL3DRenders studio site (gramnuri apps/studio-web).
# This resource owns the bucket's whole CORS policy: edit it here, not in the
# dashboard, or the next apply puts this back.
resource "cloudflare_r2_bucket_cors" "gramnuri_r2_bucket" {
  account_id  = var.cloudflare_account_id
  bucket_name = cloudflare_r2_bucket.gramnuri_r2_bucket.name
  rules = [
    {
      allowed = {
        origins = [
          "http://localhost:3000",
          "http://localhost:5173",
          "http://localhost:3002",
          "https://dev.landskipifyai.com",
          "https://landskipifyai.com",
          "https://dev.rl3drenders.com",
        ]
        methods = ["GET", "PUT", "POST", "DELETE", "HEAD"]
        headers = ["*"]
      }
      expose_headers  = ["ETag"]
      max_age_seconds = 3600
    }
  ]
}
