output "policy_name" {
  description = "Use in GCPBackendPolicy spec.default.securityPolicy"
  value       = google_compute_security_policy.gateway.name
}
