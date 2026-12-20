# One VM per entry in var.nodes, configured by var.settings.
resource "proxmox_virtual_environment_vm" "vm" {
  count           = length(var.nodes)
  stop_on_destroy = var.settings.stop_on_destroy

  node_name = var.nodes[count.index].target_node
  vm_id     = var.nodes[count.index].vm_id

  name        = "${var.settings.hostname_prefix}${var.nodes[count.index].hostname_suffix}"
  description = var.settings.description
  tags        = var.settings.tags
  on_boot     = var.settings.start_on_boot
  bios        = var.settings.bios
  machine     = var.settings.machine
  boot_order  = var.settings.boot_order

  # Optional CD-ROM drive; created only when settings.cdrom is set.
  dynamic "cdrom" {
    for_each = var.settings.cdrom != null ? [var.settings.cdrom] : []
    iterator = c
    content {
      file_id   = c.value.file_id
      interface = c.value.interface
    }
  }

  # Optional clone source; created only when settings.clone is set.
  dynamic "clone" {
    for_each = var.settings.clone != null ? [var.settings.clone] : []
    iterator = c
    content {
      node_name = c.value.clone_node_name
      vm_id     = c.value.clone_vm_id
      full      = c.value.clone_full
    }
  }

  cpu {
    cores   = var.settings.cpu_cores
    sockets = var.settings.cpu_sockets
    type    = var.settings.cpu_type
  }

  memory {
    dedicated = var.settings.memory_mb
  }

  agent {
    enabled = var.settings.qemu_agent_enabled
    timeout = var.settings.qemu_agent_timeout
  }

  network_device {
    bridge = var.settings.network_bridge
    model  = var.settings.network_model
  }

  # Cloud-init configuration shared by the VM: interface, IP config, DNS and user accounts.
  initialization {
    interface = var.settings.initialization_interface

    ip_config {
      # Static IPv4 address for this node with a /24 prefix.
      ipv4 {
        address = "${var.settings.network_ip_addr[count.index]}/24"
        gateway = var.settings.network_gateway
      }
    }

    dns {
      servers = [var.settings.network_gateway]
    }

    # One cloud-init user account per entry in settings.user_accounts.
    dynamic "user_account" {
      for_each = var.settings.user_accounts
      iterator = u
      content {
        username = u.value.user_name
        password = u.value.user_password
        keys     = u.value.ssh_public_key != null ? [u.value.ssh_public_key] : []
      }
    }
  }

  # EFI disk for the VM; always created with type 4m.
  efi_disk {
    datastore_id      = var.settings.efi_disk.datastore
    type              = "4m"
    pre_enrolled_keys = var.settings.efi_disk.pre_enrolled_keys

  }


  # One disk per entry in settings.disks.
  dynamic "disk" {
    for_each = var.settings.disks
    iterator = d
    content {
      datastore_id = d.value.datastore
      size         = d.value.size_gb
      interface    = d.value.slot
      file_format  = "raw"
      file_id      = d.value.file_id
    }
  }

  # One PCI passthrough device per entry in settings.pci_devices, numbered by list index.
  dynamic "hostpci" {
    for_each = var.settings.pci_devices
    iterator = h
    content {
      device = "hostpci${h.key}"
      id     = h.value.id
      pcie   = h.value.pcie
      rombar = h.value.rombar
    }
  }

  # Ignore cloud-init user_account changes so credential updates do not rebuild the VM.
  lifecycle {
    ignore_changes = [
      initialization["user_account"],
    ]
  }
}
