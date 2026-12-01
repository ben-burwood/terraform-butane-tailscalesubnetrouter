variable "hostname" {
  description = "Tailscale hostname for the Subnet Router"
  type        = string
}

variable "routes" {
  description = "CIDRs to advertise. Approve them in the admin console, or automatically with autoApprovers in the tailnet policy file"
  type        = list(string)

  validation {
    condition     = length(var.routes) > 0 && alltrue([for r in var.routes : can(cidrhost(r, 0))])
    error_message = "routes must be a non-empty list of valid CIDRs."
  }
}

variable "authkey" {
  description = "Single-use, pre-approved Tailscale auth key, permitted to apply advertise_tags"
  type        = string
  sensitive   = true
}

variable "advertise_tags" {
  description = "ACL tags to advertise for the Subnet Router"
  type        = list(string)
  default     = ["tag:subnet-router"]

  validation {
    condition     = alltrue([for t in var.advertise_tags : can(regex("^tag:[A-Za-z0-9-]+$", t))])
    error_message = "advertise_tags must be of the form tag:<name>."
  }
}

variable "extra_up_args" {
  description = "Additional flags passed to `tailscale up`, e.g. [\"--accept-dns=false\"]. Each element must not contain whitespace"
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for a in var.extra_up_args : !can(regex("[[:space:]]", a))])
    error_message = "extra_up_args elements must not contain whitespace."
  }
}

variable "ssh_authorized_keys" {
  description = "SSH public keys for the Flatcar core user"
  type        = list(string)
  default     = []
}

variable "butane_snippets" {
  description = "Additional Butane YAML snippets (variant flatcar) merged into the config, e.g. extra files or units"
  type        = list(string)
  default     = []
}
