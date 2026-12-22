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

  dynamic "operating_system" {
    for_each = var.settings.operating_system != null ? [var.settings.operating_system] : []
    content {
      type = operating_system.value
    }
  }

  dynamic "cdrom" {
    for_each = var.settings.cdrom != null ? [var.settings.cdrom] : []
    iterator = c
    content {
      file_id   = c.value.file_id
      interface = c.value.interface
    }
  }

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

  initialization {
    interface = var.settings.initialization_interface

    ip_config {
      ipv4 {
        address = "${var.settings.network_ip_addr[count.index]}/24"
        gateway = var.settings.network_gateway
      }
    }

    dns {
      servers = [var.settings.network_gateway]
    }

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

  efi_disk {
    datastore_id      = var.settings.efi_disk.datastore
    type              = "4m"
    pre_enrolled_keys = var.settings.efi_disk.pre_enrolled_keys

  }

  # Windows 11 refuses to install or upgrade without TPM 2.0.
  dynamic "tpm_state" {
    for_each = var.settings.tpm_state != null ? [var.settings.tpm_state] : []
    iterator = t
    content {
      datastore_id = t.value.datastore
      version      = t.value.version
    }
  }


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

  dynamic "hostpci" {
    for_each = var.settings.pci_devices
    iterator = h
    content {
      device  = "hostpci${h.key}"
      id      = h.value.id
      mapping = h.value.mapping
      pcie    = h.value.pcie
      rombar  = h.value.rombar
    }
  }

  # Ignore cloud-init user changes so credential rotation does not rebuild VMs.
  lifecycle {
    ignore_changes = [
      initialization["user_account"],
    ]
  }
}
