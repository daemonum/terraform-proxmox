provider "proxmox" {
  endpoint = data.sops_file.secrets.data["proxmox_api_url"]
  api_token = join("=", [
    data.sops_file.secrets.data["proxmox_api_user"],
    data.sops_file.secrets.data["proxmox_api_token"],
  ])
  insecure = true
}
