terraform {
  required_version = ">= 1.9.0"

  required_providers {
    butane = {
      source  = "poseidon/butane"
      version = ">= 0.15.0"
    }
  }
}
