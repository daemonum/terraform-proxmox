variable "nodes" {
  description = "Per-container identity: host, VMID, hostname suffix."
  type = list(object({
    target_node     = string
    vm_id           = number
    hostname_suffix = string
  }))
}

variable "settings" {
  description = "Shared configuration for every container in the group."
  type = object({
    start_on_boot   = optional(bool, true)
    unprivileged    = optional(bool, true)
    hostname_prefix = string
    ssh_public_key  = string
    user_password   = optional(string, null)
    network_ips     = list(string)
    network_gateway = string
    os_template     = string
    os_type         = optional(string, "debian")
    cpu_cores       = optional(number, 2)
    memory_mb       = optional(number, 512)
    disk_datastore  = optional(string, "local-zfs")
    disk_size_gb    = optional(number, 8)
    network_name    = optional(string, "eth0")
    network_bridge  = optional(string, "vmbr0")
    nesting         = optional(bool, true)
  })
}
