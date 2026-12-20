# proxmox-lxc

Provisions one or more unprivileged Proxmox LXC containers from an OS template with the `bpg/proxmox` provider. `var.nodes` carries per-container identity, while `var.settings` holds the shared configuration applied to every container.

## Usage

```hcl
locals {
  nodes = [
    { target_node = "example-node", vm_id = 1000, hostname_suffix = "01" },
  ]

  settings = {
    hostname_prefix = "example-"
    ssh_public_key  = data.sops_file.secrets.data["ssh_public_key"]
    network_ips     = [data.sops_file.secrets.data["example_ip_address"]]
    network_gateway = data.sops_file.secrets.data["network_gateway"]
    os_template     = "local:vztmpl/debian-13-standard.tar.zst"
    disk_size_gb    = 20
  }
}

module "example_containers" {
  source   = "../../modules/proxmox-lxc"
  nodes    = local.nodes
  settings = local.settings
}
```

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_nodes"></a> [nodes](#input\_nodes) | Per-container identity: which Proxmox host it lands on, its VMID, and its hostname suffix (appended to settings.hostname\_prefix). | <pre>list(object({<br/>    target_node     = string<br/>    vm_id           = number<br/>    hostname_suffix = string<br/>  }))</pre> | n/a | yes |
| <a name="input_settings"></a> [settings](#input\_settings) | Configuration shared by every container in this group: sizing, disk, network, and the OS template it's created from. Per-container identity comes from var.nodes instead. | <pre>object({<br/>    start_on_boot   = optional(bool, true)<br/>    unprivileged    = optional(bool, true)<br/>    hostname_prefix = string<br/>    ssh_public_key  = string<br/>    user_password   = optional(string, null)<br/>    network_ips     = list(string)<br/>    network_gateway = string<br/>    os_template     = string<br/>    os_type         = optional(string, "debian")<br/>    cpu_cores       = optional(number, 2)<br/>    memory_mb       = optional(number, 512)<br/>    disk_datastore  = optional(string, "local-zfs")<br/>    disk_size_gb    = optional(number, 8)<br/>    network_name    = optional(string, "eth0")<br/>    network_bridge  = optional(string, "vmbr0")<br/>    nesting         = optional(bool, true)<br/>  })</pre> | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->
