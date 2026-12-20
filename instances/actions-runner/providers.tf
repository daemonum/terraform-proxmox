provider "proxmox" {
  endpoint  = var.PROXMOX_API_URL
  api_token = "${var.PROXMOX_API_USER}=${var.PROXMOX_API_TOKEN}"
  insecure  = true
}
