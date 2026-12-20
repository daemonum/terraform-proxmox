# VM identity and shared settings.
locals {
  # Unused leftover; the module reads local.nodes below.
  node = [{ target_node = "pazuzu", vm_id = 1901, hostname_suffix = "" }]

  # Per-VM identity used by the module.
  nodes = [{
    target_node     = "bael"
    vm_id           = 1901
    hostname_suffix = "01"
    }
  ]
  # Shared VM settings.
  settings = {
    hostname_prefix = "game-client-"
    description     = "Archlinux Gaming VM"
    tags            = ["game", "prod", "steam"]

    # Clone source VM for the game client.
    clone = {
      clone_node_name = "bael"
      clone_vm_id     = 9002
      clone_full      = true
    }

    cpu_cores   = 12
    cpu_sockets = 1
    cpu_type    = "host"
    memory_mb   = 24576

    bios               = "ovmf"
    machine            = "q35"
    qemu_agent_enabled = true

    network_bridge  = "vmbr0"
    network_model   = "virtio"
    network_ips     = [var.game_ips]
    network_gateway = var.network_gateway

    user_accounts = [{
      user_name      = var.user_name
      user_password  = var.user_password
      ssh_public_key = file(var.ssh_servers_public_key)
    }]

    # EFI disk settings.
    efi_disk = {
      datastore         = "local-zfs"
      pre_enrolled_keys = false
    }

    disks = [{
      datastore = "local-zfs"
      size_gb   = 1000
      slot      = "virtio0"
      file_id   = null
    }]

    pci_devices = [{
      id     = "0000:01:00.0"
      pcie   = true
      rombar = true
    }]
  }
}
