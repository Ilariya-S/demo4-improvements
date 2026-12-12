# Cloud Armor policy for backends behind main-gateway.
# Attached per Service with GCPBackendPolicy (app chart, Kibana manifests).
resource "google_compute_security_policy" "gateway" {
  name        = var.policy_name
  description = "WAF (OWASP) + rate limiting for main-gateway backends"
  type        = "CLOUD_ARMOR"

  # --- WAF: preconfigured OWASP rules, sensitivity 1 = fewest false positives ---
  dynamic "rule" {
    for_each = {
      1000 = "sqli-v33-stable"             # SQL injection
      1010 = "xss-v33-stable"              # cross-site scripting
      1020 = "lfi-v33-stable"              # local file inclusion (../../etc/passwd)
      1030 = "rce-v33-stable"              # remote code execution
      1040 = "scannerdetection-v33-stable" # known scanners (sqlmap, nikto...)
    }
    content {
      priority    = rule.key
      action      = "deny(403)"
      preview     = var.waf_preview
      description = "WAF ${rule.value}"
      match {
        expr {
          expression = "evaluatePreconfiguredWaf('${rule.value}', {'sensitivity': 1})"
        }
      }
    }
  }

  # --- Brute force: POST /login per IP ---
  rule {
    priority    = 2000
    action      = "throttle"
    preview     = var.rate_limit_preview
    description = "Login brute force: ${var.login_limit_per_minute}/min per IP"
    match {
      expr {
        expression = "request.path.matches('^/login') && request.method == 'POST'"
      }
    }
    rate_limit_options {
      conform_action = "allow"
      exceed_action  = "deny(429)"
      enforce_on_key = "IP"
      rate_limit_threshold {
        count        = var.login_limit_per_minute
        interval_sec = 60
      }
    }
  }

  # --- Simple flood protection: all requests per IP ---
  rule {
    priority    = 3000
    action      = "throttle"
    preview     = var.rate_limit_preview
    description = "Global: ${var.global_limit_per_minute}/min per IP"
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    rate_limit_options {
      conform_action = "allow"
      exceed_action  = "deny(429)"
      enforce_on_key = "IP"
      rate_limit_threshold {
        count        = var.global_limit_per_minute
        interval_sec = 60
      }
    }
  }

  # --- Default: allow everything else (must exist, lowest priority) ---
  rule {
    priority    = 2147483647
    action      = "allow"
    description = "Default allow"
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
  }
}
