terraform {
  required_version = ">= 1.11.3"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.109"
    }
    talos = {
      source  = "siderolabs/talos"
      version = "~> 0.11.0"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 5.0"
    }
  }

  backend "http" {
    address        = "https://gitlab.com/api/v4/projects/67072965/terraform/state/test-k8s01"
    lock_address   = "https://gitlab.com/api/v4/projects/67072965/terraform/state/test-k8s01/lock"
    unlock_address = "https://gitlab.com/api/v4/projects/67072965/terraform/state/test-k8s01/lock"
    lock_method    = "POST"
    unlock_method  = "DELETE"
    retry_wait_min = 5
  }
}
