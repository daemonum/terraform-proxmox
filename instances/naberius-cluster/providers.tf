# Proxmox provider using the API endpoint and token from SOPS secrets.
provider "proxmox" {
  endpoint = data.sops_file.secrets.data["proxmox_api_url"]
  api_token = join("=", [
    data.sops_file.secrets.data["proxmox_api_user"],
    data.sops_file.secrets.data["proxmox_api_token"],
  ])
  # Skip TLS verification of the Proxmox API certificate.
  insecure = true
}
