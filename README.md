# Tailscale Subnet Router - Flatcar - Terraform

Terraform Module to renders an [Ignition](https://coreos.github.io/ignition/) config for a [Tailscale Subnet Router](https://tailscale.com/docs/features/subnet-routers) running on [Flatcar Container Linux](https://www.flatcar.org/).

Tailscale runs natively from the [Flatcar sysext-bakery](https://flatcar.github.io/sysext-bakery/tailscale/) system extension (no Docker), which is kept updated by `systemd-sysupdate`.

The module is platform agnostic: it only outputs the Ignition config, to be used as user data to boot Flatcar OS.

## How it works

- [`flatcar.bu`](flatcar.bu) is the static base Butane config:
  - installs the latest Tailscale sysext on first boot (`tailscale-install.service`)
  - enables [IP forwarding](https://tailscale.com/docs/features/subnet-routers#enable-ip-forwarding)
  - keeps the sysext up to date with `systemd-sysupdate.timer`, flagging `/run/reboot-required` when it changes
- Per-deployment values are written to `/etc/tailscale/authkey`, `/etc/tailscale/tailscale.env` and `/etc/hostname` and merged in as a Butane snippet.
- `hostname` sets both the OS hostname (`/etc/hostname`) and the Tailscale hostname, so the machine has the same name on the box and in the tailnet.
- On first boot `tailscale-up.service` logs in, advertises the tags and routes, and deletes the auth key.

## Usage

```hcl
module "subnet_router_ignition" {
  source = "git::https://github.com/ben-burwood/terraform-butane-tailscalesubnetrouter.git?ref=<tag-or-sha>"

  hostname = "subnet-router"
  routes   = ["<CIDR>"]
  authkey  = var.tailscale_authkey # single-use, pre-approved, permitted to apply advertise_tags

  # Optional
  advertise_tags      = ["tag:subnet-router"]
  extra_up_args       = ["--accept-dns=false"]
  ssh_authorized_keys = []
  butane_snippets     = []
}

# user_data = module.subnet_router_ignition.ignition
```

The auth key is single-use, so ignore changes to `user_data` on the instance (or replace the instance with a fresh key) rather than re-applying it.

### Inputs

| Name | Description | Type | Default |
|---|---|---|---|
| `hostname` | OS and Tailscale hostname (single DNS label) | `string` | required |
| `routes` | CIDRs to advertise | `list(string)` | required |
| `authkey` | Single-use, pre-approved Tailscale auth key (sensitive) | `string` | required |
| `advertise_tags` | ACL tags to advertise | `list(string)` | `["tag:subnet-router"]` |
| `extra_up_args` | Additional `tailscale up` flags | `list(string)` | `[]` |
| `ssh_authorized_keys` | SSH public keys for the `core` user | `list(string)` | `[]` |
| `butane_snippets` | Additional Butane YAML snippets to merge | `list(string)` | `[]` |

### Outputs

| Name | Description |
|---|---|
| `ignition` | Rendered Ignition config (sensitive) |

## Terraform Route Approval

Advertised routes must be approved in the admin console, or automatically with `autoApprovers` in the tailnet policy file:

```json
"autoApprovers": {
  "routes": {
    "<CIDR>": ["tag:subnet-router"]
  }
}
```

## Without Terraform

Build the Ignition config with [Butane](https://coreos.github.io/butane/getting-started/) and [just](https://just.systems/):

1. Generate a single-use, pre-approved auth key in the admin console and save it to `authkey` (or pass it to `just ign <key>`)
2. Copy `tailscale.env.example` to `tailscale.env` and set the hostname, tags and routes, and save the same hostname to `hostname` (sets `/etc/hostname`)
3. Run `just ign`, which compiles `flatcar.bu` and then merges in the local files via `local.bu`
4. Launch a Flatcar instance with `flatcar.ign` as user data
