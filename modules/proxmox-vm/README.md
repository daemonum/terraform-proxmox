# proxmox-vm

Provisions one or more Proxmox VMs with the `bpg/proxmox` provider. The module creates one `proxmox_virtual_environment_vm` resource per entry in `var.nodes`, applying the shared configuration from `var.settings` to each.

## Design: nodes vs settings

`var.nodes` carries per-VM identity: `target_node`, `vm_id` and `hostname_suffix` (appended to `settings.hostname_prefix`). `var.settings` holds the configuration shared by every VM in the group: placement, sizing, disks, network, cloud-init user accounts and PCI passthrough. Keeping identity separate lets an instance describe control-plane and worker groups as lists of nodes while reusing one settings object (merged from a base profile).

## Usage

```hcl
locals {
  nodes = [
    { target_node = "example-node", vm_id = 1101, hostname_suffix = "cp-01" },
  ]

  settings = {
    hostname_prefix           = "example-"
    network_gateway           = data.sops_file.secrets.data["network_gateway"]
    network_ip_addr           = [data.sops_file.secrets.data["control_ip_address.0"]]
    initialization_interface  = "ide0"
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

## Inputs

### `nodes` attributes

| Attribute | Type | Default | Description |
| --- | --- | --- | --- |
| `target_node` | `string` | required | Proxmox node the VM is created on. |
| `vm_id` | `number` | required | Proxmox VMID for the VM. |
| `hostname_suffix` | `string` | required | Appended to `settings.hostname_prefix` to form the VM name. |

### `settings` attributes

| Attribute | Type | Default | Description |
| --- | --- | --- | --- |
| `hostname_prefix` | `string` | `""` | Prefix for the VM name. |
| `description` | `string` | `""` | VM description. |
| `tags` | `list(string)` | `[]` | Tags assigned to the VM. |
| `stop_on_destroy` | `bool` | `true` | Whether to stop rather than shutdown on VM destroy. |
| `start_on_boot` | `bool` | `true` | Start VM on node boot (`on_boot`). |
| `bios` | `string` | `"ovmf"` | BIOS type. |
| `machine` | `string` | `"q35"` | Machine type. |
| `boot_order` | `list(string)` | `null` | Boot device order. |
| `cdrom` | `object` | `null` | Optional CD-ROM drive. |
| `cdrom.file_id` | `string` | required when `cdrom` set | CD-ROM image file ID. |
| `cdrom.interface` | `string` | `"ide2"` | CD-ROM interface. |
| `clone` | `object` | `null` | Optional clone source. |
| `clone.clone_node_name` | `string` | `null` | Node holding the source VM to clone. |
| `clone.clone_vm_id` | `number` | `null` | VMID of the source VM to clone. |
| `clone.clone_full` | `bool` | `true` | Whether to create a full clone. |
| `cpu_cores` | `number` | `2` | CPU cores per socket. |
| `cpu_sockets` | `number` | `1` | Number of CPU sockets. |
| `cpu_type` | `string` | `"host"` | CPU type exposed to the VM. |
| `memory_mb` | `number` | `2048` | Dedicated memory in MB. |
| `qemu_agent_enabled` | `bool` | `true` | Enable the QEMU guest agent. |
| `qemu_agent_timeout` | `string` | `"15s"` | Timeout for the QEMU guest agent. |
| `network_bridge` | `string` | `"vmbr0"` | Bridge for the network device. |
| `network_model` | `string` | `"virtio"` | Network device model. |
| `network_ip_addr` | `list(string)` | required | Static IPv4 address per node, in `nodes` order. |
| `network_gateway` | `string` | required | Default gateway, also used as DNS server. |
| `initialization_interface` | `string` | `"ide2"` | Interface used for the cloud-init drive. |
| `user_accounts.user_name` | `string` | `"daemonum"` | Username of a cloud-init user account. |
| `user_accounts.user_password` | `string` | `null` | Password of a cloud-init user account. |
| `user_accounts.ssh_public_key` | `string` | `null` | SSH public key for a cloud-init user account. |
| `user_accounts` | `list(object)` | `[]` | Cloud-init user accounts. |
| `efi_disk` | `object` | `null` | EFI disk settings; callers must set it. |
| `efi_disk.datastore` | `string` | `"local-zfs"` | Datastore for the EFI disk. |
| `efi_disk.type` | `string` | `"4m"` | Declared EFI disk type (currently ignored; the module always uses `4m`). |
| `efi_disk.pre_enrolled_keys` | `bool` | `false` | Pre-enroll keys in the EFI disk. |
| `disks.datastore` | `string` | `"local-zfs"` | Datastore for a disk. |
| `disks.size_gb` | `number` | `30` | Disk size in GB. |
| `disks.slot` | `string` | `"virtio0"` | Disk interface slot. |
| `disks.file_id` | `string` | `null` | Source file ID for a disk. |
| `disks` | `list(object)` | required | Disks attached to each VM. |
| `pci_devices.id` | `string` | required when `pci_devices` set | PCI device ID. |
| `pci_devices.pcie` | `bool` | `false` | Attach the device as PCIe. |
| `pci_devices.rombar` | `bool` | `true` | Expose the device option ROM. |
| `pci_devices` | `list(object)` | `[]` | PCI devices passed through to the VM. |

## Outputs

| Name | Description |
| --- | --- |
| `vm_names` | Names of the created VMs, in `var.nodes` order. |
| `vm_ids` | Proxmox VMIDs of the created VMs, in `var.nodes` order. |

## Notes

- The resource uses `count` over `var.nodes`, so reordering `nodes` changes resource addresses and can replace VMs.
- `network_ip_addr` is indexed per node and appended with a `/24` prefix; the gateway is also used as the DNS server.
- On `q35`, only `ide0` and `ide2` are exposed. Put the NoCloud/cloud-init drive on `ide0` when a CD-ROM uses `ide2`.
- A `lifecycle` `ignore_changes` on `initialization["user_account"]` means credential changes do not rebuild VMs.
- `efi_disk` defaults to `null`, but the module reads it unconditionally, so callers must set `efi_disk`. `efi_disk.type` is currently ignored; the module always uses `4m`.
- Changing `vm_id`, `target_node`, `disks`, `clone`, `bios`, `machine` or `efi_disk` can force replacement.
