# One container per entry in var.nodes, configured by var.settings.
resource "proxmox_virtual_environment_container" "lxc" {
  count        = length(var.nodes)
  node_name    = var.nodes[count.index].target_node
  vm_id        = var.nodes[count.index].vm_id
  started      = var.settings.start_on_boot
  unprivileged = var.settings.unprivileged

  # Container initialization: hostname, user account and static IPv4.
  initialization {
    hostname = "${var.settings.hostname_prefix}${var.nodes[count.index].hostname_suffix}"

    user_account {
      keys     = [var.settings.ssh_public_key]
      password = var.settings.user_password
    }

    ip_config {
      # Static IPv4 address for this node with a /24 prefix.
      ipv4 {
        address = "${var.settings.network_ips[count.index]}/24"
        gateway = var.settings.network_gateway
      }
    }
  }

  operating_system {
    template_file_id = var.settings.os_template
    type             = var.settings.os_type
  }

  cpu {
    cores = var.settings.cpu_cores
  }

  memory {
    dedicated = var.settings.memory_mb
  }

  network_interface {
    name   = var.settings.network_name
    bridge = var.settings.network_bridge
  }

  disk {
    datastore_id = var.settings.disk_datastore
    size         = var.settings.disk_size_gb
  }

  features {
    nesting = var.settings.nesting
  }
}
