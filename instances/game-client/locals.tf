locals {
  # Runs on pazuzu. Template 9003 lives on bael; the provider clones there, then migrates the VM and its local disks to pazuzu.
  nodes = [{
    target_node     = "pazuzu"
    vm_id           = 1901
    hostname_suffix = "01"
    }
  ]
  settings = {
    hostname_prefix  = "game-client-"
    description      = "Windows 11 Gaming VM"
    tags             = ["game", "prod", "steam"]
    operating_system = "win11"

    clone = {
      clone_node_name = "bael"
      clone_vm_id     = 9003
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
    network_ip_addr = [data.sops_file.secrets.data["game_client_ip_address"]]
    network_gateway = data.sops_file.secrets.data["network_gateway"]

    user_accounts = [{
      user_name      = data.sops_file.secrets.data["user_name"]
      user_password  = data.sops_file.secrets.data["user_password"]
      ssh_public_key = data.sops_file.secrets.data["ssh_servers_public_key"]
    }]

    tpm_state = {
      datastore = "local-zfs"
      version   = "v2.0"
    }

    # Secure boot needs the 4m EFI disk with Microsoft keys enrolled.
    efi_disk = {
      datastore         = "local-zfs"
      pre_enrolled_keys = true
    }

    disks = [{
      datastore = "local-zfs"
      size_gb   = 1000
      slot      = "virtio0"
      file_id   = null
    }]

    # Passthrough by mapping because a raw PCI id needs root login, not an API token.
    pci_devices = [{
      mapping = "pazuzu-geforce-3080-ti"
      pcie    = true
      rombar  = true
    }]
  }
}
