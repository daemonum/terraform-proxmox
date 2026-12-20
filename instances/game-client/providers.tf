provider "proxmox" {
  endpoint  = var.proxmox_url
  api_token = "${var.proxmox_id}=${var.proxmox_secret}"
  insecure  = true
}
