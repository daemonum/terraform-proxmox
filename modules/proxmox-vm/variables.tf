variable "nodes" {
  description = "Per-VM identity: which Proxmox host it lands on, its VMID, and its hostname suffix (appended to settings.hostname_prefix)."
  type = list(object({
    target_node     = string
    vm_id           = number
    hostname_suffix = string
  }))
}

variable "settings" {
  description = "Configuration shared by every VM in this group: placement, sizing, disks, network, and cloud-init user data. Per-VM identity (node, VMID, hostname) comes from var.nodes instead."
  type = object({
    hostname_prefix = optional(string, "")
    description     = optional(string, "")
    tags            = optional(list(string), [])

    stop_on_destroy = optional(bool, true)
    agent_enabled   = optional(bool, true)
    agent_timeout   = optional(string, "15s")

    start_on_boot = optional(bool, false)
    bios          = optional(string, "ovmf")
    machine       = optional(string, "q35")
    boot_order    = optional(list(string), null)

    cdrom = optional(object({
      file_id   = string
      interface = optional(string, "ide2")
    }), null)

    clone = optional(object({
      clone_node_name = optional(string)
      clone_vm_id     = optional(number)
      clone_full      = optional(bool, true)
    }), null)

    cpu_cores   = optional(number, 2)
    cpu_sockets = optional(number, 1)
    cpu_type    = optional(string, "host")
    memory_mb   = optional(number, 2048)

    qemu_agent_enabled = optional(bool, true)

    network_bridge           = optional(string, "vmbr0")
    network_model            = optional(string, "virtio")
    network_ip_addr          = list(string)
    network_gateway          = string
    initialization_interface = optional(string, "ide2")

    user_accounts = optional(list(object({
      user_name      = optional(string, "daemonum")
      user_password  = optional(string, null)
      ssh_public_key = optional(string)
    })), [])

    efi_disk = optional(object({
      datastore         = optional(string, "local-zfs")
      type              = optional(string, "4m")
      pre_enrolled_keys = optional(bool, false)
    }), null)

    disks = list(object({
      datastore = optional(string, "local-zfs")
      size_gb   = optional(number, 30)
      slot      = optional(string, "virtio0")
      file_id   = optional(string)
    }))

    pci_devices = optional(list(object({
      id     = string
      pcie   = optional(bool, false)
      rombar = optional(bool, true)
    })), [])
  })
}
