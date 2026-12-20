resource "proxmox_download_file" "talos_iso" {
  for_each     = local.talos_hosts
  file_name    = "talos-nocloud-amd64.iso"
  content_type = "iso"
  datastore_id = "local"
  node_name    = each.key
  overwrite    = false

  url = "https://factory.talos.dev/image/${data.sops_file.secrets.data["talos_schematic"]}/${data.sops_file.secrets.data["talos_version"]}/nocloud-amd64.iso"
}

resource "proxmox_download_file" "talos_nvidia_iso" {
  for_each     = local.talos_hosts_gpu
  file_name    = "talos-nvidia-nocloud-amd64.iso"
  content_type = "iso"
  datastore_id = "local"
  node_name    = each.key
  overwrite    = false

  url = "https://factory.talos.dev/image/${data.sops_file.secrets.data["talos_nvidia_schematic"]}/${data.sops_file.secrets.data["talos_version"]}/nocloud-amd64.iso"
}
