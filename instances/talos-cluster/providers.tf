provider "proxmox" {
  endpoint = data.sops_file.servers.data["proxmox_api_url"]
  api_token = join("=", [
    data.sops_file.servers.data["proxmox_api_user"],
    data.sops_file.servers.data["proxmox_api_token"],
  ])
  insecure = true
}
