variable "nodes" {
  description = "Per-VM identity: host, VMID, hostname suffix."
  type = list(object({
    target_node     = string
    vm_id           = number
    hostname_suffix = string
  }))
}

variable "settings" {
  description = "Shared configuration for every VM in the group."
  type = object({
    hostname_prefix = optional(string, "")
    description     = optional(string, "")
    tags            = optional(list(string), [])

    stop_on_destroy  = optional(bool, true)
    start_on_boot    = optional(bool, true)
    bios             = optional(string, "ovmf")
    machine          = optional(string, "q35")
    boot_order       = optional(list(string), null)
    operating_system = optional(string, null)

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
    qemu_agent_timeout = optional(string, "15s")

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

    tpm_state = optional(object({
      datastore = optional(string, "local-zfs")
      version   = optional(string, "v2.0")
    }), null)

    disks = list(object({
      datastore = optional(string, "local-zfs")
      size_gb   = optional(number, 30)
      slot      = optional(string, "virtio0")
      file_id   = optional(string)
    }))

    pci_devices = optional(list(object({
      id      = optional(string)
      mapping = optional(string)
      pcie    = optional(bool, false)
      rombar  = optional(bool, true)
    })), [])
  })

  validation {
    condition     = alltrue([for d in var.settings.pci_devices : (d.id == null) != (d.mapping == null)])
    error_message = "Each pci_devices entry must set exactly one of id or mapping."
  }
}
