# Flatcar Tailscale Subnet Router - Ignition config
#
# flatcar.bu is the static base config.
# Per-deployment values (auth key, hostname, tags, routes, SSH keys) are merged in as a Butane snippet.

locals {
  tailscale_env = <<-EOT
    TS_HOSTNAME=${var.hostname}
    TS_TAGS=${join(",", var.advertise_tags)}
    TS_ROUTES=${join(",", var.routes)}
    TS_EXTRA_ARGS=${join(" ", var.extra_up_args)}
  EOT

  snippet = yamlencode(merge(
    {
      variant = "flatcar"
      version = "1.0.0"

      storage = {
        files = [
          {
            # One-time auth key, deleted by tailscale-up.service after first successful login
            path     = "/etc/tailscale/authkey"
            mode     = 384 # 0600
            contents = { inline = var.authkey }
          },
          {
            path     = "/etc/tailscale/tailscale.env"
            mode     = 420 # 0644
            contents = { inline = local.tailscale_env }
          },
          {
            # Static OS hostname, matching the Tailscale hostname
            path      = "/etc/hostname"
            mode      = 420 # 0644
            overwrite = true
            contents  = { inline = var.hostname }
          },
        ]
      }
    },
    length(var.ssh_authorized_keys) > 0 ? {
      passwd = {
        users = [{ name = "core", ssh_authorized_keys = var.ssh_authorized_keys }]
      }
    } : {}
  ))
}

data "butane_config" "this" {
  content  = file("${path.module}/flatcar.bu")
  snippets = concat([local.snippet], var.butane_snippets)
  strict   = true
}
