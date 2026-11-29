terraform {

  required_version = ">= 1.11.3"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "=0.109.0"
    }

  backend "http" {
    address        = "https://gitlab.com/api/v4/projects/67072965/terraform/state/prod-game"
    lock_address   = "https://gitlab.com/api/v4/projects/67072965/terraform/state/prod-game/lock"
    unlock_address = "https://gitlab.com/api/v4/projects/67072965/terraform/state/prod-game/lock"
    lock_method    = "POST"
    unlock_method  = "DELETE"
    retry_wait_min = 5
  }
  }
}
