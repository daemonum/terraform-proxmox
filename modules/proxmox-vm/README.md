# proxmox-vm

Provisions one or more Proxmox VMs with the `bpg/proxmox` provider, supporting Talos ISO boot, template clones and PCIe passthrough. `var.nodes` carries per-VM identity, while `var.settings` holds the shared configuration applied to every VM. Always set `efi_disk`: the module reads it unconditionally and always uses a 4m EFI disk, so `efi_disk.type` has no effect.

## Usage

```hcl
locals {
  nodes = [
    { target_node = "example-node", vm_id = 1101, hostname_suffix = "cp-01" },
  ]

  settings = {
    hostname_prefix          = "example-"
    network_gateway          = data.sops_file.secrets.data["network_gateway"]
    network_ip_addr          = [data.sops_file.secrets.data["control_ip_address.0"]]
    initialization_interface = "ide0"
    efi_disk = {
      datastore = "local-zfs"
    }
    disks = [
      { datastore = "local-zfs", slot = "virtio0", size_gb = 100 },
    ]
  }
}

module "example_vms" {
  source   = "../../modules/proxmox-vm"
  nodes    = local.nodes
  settings = local.settings
}
```

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_nodes"></a> [nodes](#input\_nodes) | Per-VM identity: host, VMID, hostname suffix. | <pre>list(object({<br/>    target_node     = string<br/>    vm_id           = number<br/>    hostname_suffix = string<br/>  }))</pre> | n/a | yes |
| <a name="input_settings"></a> [settings](#input\_settings) | Shared configuration for every VM in the group. | <pre>object({<br/>    hostname_prefix = optional(string, "")<br/>    description     = optional(string, "")<br/>    tags            = optional(list(string), [])<br/><br/>    stop_on_destroy  = optional(bool, true)<br/>    start_on_boot    = optional(bool, true)<br/>    bios             = optional(string, "ovmf")<br/>    machine          = optional(string, "q35")<br/>    boot_order       = optional(list(string), null)<br/>    operating_system = optional(string, null)<br/><br/>    cdrom = optional(object({<br/>      file_id   = string<br/>      interface = optional(string, "ide2")<br/>    }), null)<br/><br/>    clone = optional(object({<br/>      clone_node_name = optional(string)<br/>      clone_vm_id     = optional(number)<br/>      clone_full      = optional(bool, true)<br/>    }), null)<br/><br/>    cpu_cores   = optional(number, 2)<br/>    cpu_sockets = optional(number, 1)<br/>    cpu_type    = optional(string, "host")<br/>    memory_mb   = optional(number, 2048)<br/><br/>    qemu_agent_enabled = optional(bool, true)<br/>    qemu_agent_timeout = optional(string, "15s")<br/><br/>    network_bridge           = optional(string, "vmbr0")<br/>    network_model            = optional(string, "virtio")<br/>    network_ip_addr          = list(string)<br/>    network_gateway          = string<br/>    initialization_interface = optional(string, "ide2")<br/><br/>    user_accounts = optional(list(object({<br/>      user_name      = optional(string, "daemonum")<br/>      user_password  = optional(string, null)<br/>      ssh_public_key = optional(string)<br/>    })), [])<br/><br/>    efi_disk = optional(object({<br/>      datastore         = optional(string, "local-zfs")<br/>      type              = optional(string, "4m")<br/>      pre_enrolled_keys = optional(bool, false)<br/>    }), null)<br/><br/>    tpm_state = optional(object({<br/>      datastore = optional(string, "local-zfs")<br/>      version   = optional(string, "v2.0")<br/>    }), null)<br/><br/>    disks = list(object({<br/>      datastore = optional(string, "local-zfs")<br/>      size_gb   = optional(number, 30)<br/>      slot      = optional(string, "virtio0")<br/>      file_id   = optional(string)<br/>    }))<br/><br/>    pci_devices = optional(list(object({<br/>      id      = optional(string)<br/>      mapping = optional(string)<br/>      pcie    = optional(bool, false)<br/>      rombar  = optional(bool, true)<br/>    })), [])<br/>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_vm_ids"></a> [vm\_ids](#output\_vm\_ids) | Created VM VMIDs, in nodes order. |
| <a name="output_vm_names"></a> [vm\_names](#output\_vm\_names) | Created VM names, in nodes order. |
<!-- END_TF_DOCS -->
