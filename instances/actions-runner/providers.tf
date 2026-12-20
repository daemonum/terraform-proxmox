# Proxmox provider using API credentials from input variables.
provider "proxmox" {
  endpoint  = var.PROXMOX_API_URL
  api_token = "${var.PROXMOX_API_USER}=${var.PROXMOX_API_TOKEN}"
  # Skip TLS verification of the Proxmox API certificate.
  insecure = true
}
