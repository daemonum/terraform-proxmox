# Container identity and shared settings.
locals {
  # Per-container identity.
  nodes = [{
    target_node     = "bael"
    vm_id           = 1000
    hostname_suffix = "01"
    }
  ]

  # Shared container settings.
  settings = {
    hostname_prefix = "actions-runner-"
    description     = "GitHub Actions Runner for automated continuous integration and deployment pipelines"
    os_template     = "local:vztmpl/debian-13-standard_13.1-2_amd64.tar.zst"
    cpu_cores       = 2
    memory_mb       = 4096
    user_password   = var.USER_PASSWORD
    network_ips     = [var.ACTIONS_RUNNER_IP_ADDRESS]
    network_gateway = var.NETWORK_GATEWAY
    ssh_public_key  = trimspace(file(pathexpand(var.SSH_SERVERS_PUBLIC_KEY)))
    disk_size       = 20
  }
}
