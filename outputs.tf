output "ignition" {
  description = "Rendered Ignition config, for use as instance user data"
  value       = data.butane_config.this.rendered
  sensitive   = true
}
