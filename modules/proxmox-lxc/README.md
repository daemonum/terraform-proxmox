# proxmox-lxc

Provisions one or more Proxmox LXC containers with the `bpg/proxmox` provider. The module creates one `proxmox_virtual_environment_container` resource per entry in `var.nodes`, applying the shared configuration from `var.settings` to each.

## Design: nodes vs settings

`var.nodes` carries per-container identity: `target_node`, `vm_id` and `hostname_suffix` (appended to `settings.hostname_prefix`). `var.settings` holds the configuration shared by every container in the group: the OS template, sizing, disk, network and credentials. Keeping identity separate lets one settings object describe a group of containers listed in `var.nodes`.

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

## Inputs

### `nodes` attributes

| Attribute | Type | Default | Description |
| --- | --- | --- | --- |
| `target_node` | `string` | required | Proxmox node the container is created on. |
| `vm_id` | `number` | required | Proxmox VMID for the container. |
| `hostname_suffix` | `string` | required | Appended to `settings.hostname_prefix` to form the hostname. |

### `settings` attributes

| Attribute | Type | Default | Description |
| --- | --- | --- | --- |
| `start_on_boot` | `bool` | `true` | Whether to start the container. |
| `unprivileged` | `bool` | `true` | Create the container as unprivileged. |
| `hostname_prefix` | `string` | required | Prefix for the container hostname. |
| `ssh_public_key` | `string` | required | SSH public key for the container user. |
| `user_password` | `string` | `null` | Password for the container user. |
| `network_ips` | `list(string)` | required | Static IPv4 address per container, in `nodes` order. |
| `network_gateway` | `string` | required | Default gateway. |
| `os_template` | `string` | required | OS template file ID. |
| `os_type` | `string` | `"debian"` | OS type. |
| `cpu_cores` | `number` | `2` | CPU cores. |
| `memory_mb` | `number` | `512` | Dedicated memory in MB. |
| `disk_datastore` | `string` | `"local-zfs"` | Datastore for the root disk. |
| `disk_size_gb` | `number` | `8` | Root disk size in GB. |
| `network_name` | `string` | `"eth0"` | Network interface name. |
| `network_bridge` | `string` | `"vmbr0"` | Bridge for the network interface. |
| `nesting` | `bool` | `true` | Enable nesting in container features. |

## Outputs

This module defines no outputs.

## Notes

- The resource uses `count` over `var.nodes`, so reordering `nodes` changes resource addresses and can replace containers.
- `network_ips` entries are appended with a `/24` prefix.
- `unprivileged` and `nesting` default to `true`.
- The disk size attribute is `disk_size_gb`.
- `settings.start_on_boot` is passed to the provider `started` attribute (whether the container is running); the module does not set the container start-on-boot option.
