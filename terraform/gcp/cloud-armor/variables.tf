variable "project_id" {
  type    = string
  default = "uats-005-infra"
}

variable "policy_name" {
  type    = string
  default = "demo4-gateway-armor"
}

variable "waf_preview" {
  description = "true = WAF rules only log what they would block"
  type        = bool
  default     = true
}

variable "rate_limit_preview" {
  description = "true = rate-limit rules only log"
  type        = bool
  default     = true
}

variable "login_limit_per_minute" {
  description = "Max POST /login per IP per minute (brute force)"
  type        = number
  default     = 10
}

variable "global_limit_per_minute" {
  description = "Max requests per IP per minute for everything (page = HTML + CSS + JS + images)"
  type        = number
  default     = 600
}
