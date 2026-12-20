# Proxmox provider using API credentials from input variables.
provider "proxmox" {
  endpoint  = var.proxmox_url
  api_token = "${var.proxmox_id}=${var.proxmox_secret}"
  # Skip TLS verification of the Proxmox API certificate.
  insecure = true
}
