# Cloud Armor for main-gateway (U0-53)

WAF + rate limiting in front of the CinemaBooking backend, at the Google load balancer edge.

## What it does

| Priority | Rule | Action |
| --- | --- | --- |
| 1000–1040 | OWASP preconfigured WAF: SQLi, XSS, LFI, RCE, scanner detection (sensitivity 1) | deny 403 |
| 2000 | `POST /login` > 10/min per IP (brute force) | throttle → 429 |
| 3000 | any request > 600/min per IP (flood) | throttle → 429 |
| default | everything else | allow |

All rules start in **preview** (log only). Switch `waf_preview` / `rate_limit_preview` to `false` after checking the logs.

## Files

- `*.tf` — the security policy (`demo4-gateway-armor`)
- `k8s/gcpbackendpolicy.yaml` — attaches the policy to Service `cinema-cinema-booking` (namespace `app`)

## Status: NOT applied

The project runs on a **GCP trial billing account**: Cloud Armor quota `SECURITY_POLICY_RULES = 0`,
and it can be raised only on a paid billing account. `terraform plan` is valid; `apply` fails with
`Quota 'SECURITY_POLICY_RULES' exceeded. Limit: 0.0`.

## How to enable (paid billing account)

1. `terraform apply` (from `main`)
2. `kubectl apply -f k8s/gcpbackendpolicy.yaml` — only after the policy exists
3. Test in preview: `curl "https://136-68-49-91.sslip.io/login?username=%27%20OR%201%3D1--"`, then check
   Logs Explorer: `jsonPayload.previewSecurityPolicy.outcome="DENY"`
4. Set both preview variables to `false` → `terraform apply` → expect 403 (WAF) and 429 (rate limit)
