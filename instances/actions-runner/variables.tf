variable "PROXMOX_API_URL" {
  description = "Proxmox API endpoint."
  type        = string
}

variable "PROXMOX_API_USER" {
  description = "Proxmox API token ID."
  type        = string
}

variable "PROXMOX_API_TOKEN" {
  description = "Proxmox API token secret."
  type        = string
  sensitive   = true
}

variable "ACTIONS_RUNNER_IP_ADDRESS" {
  description = "Runner container static IP address."
  type        = string
}

variable "NETWORK_GATEWAY" {
  description = "Runner container default gateway."
  type        = string
}

variable "SSH_SERVERS_PUBLIC_KEY" {
  description = "Runner container default user SSH public key."
  type        = string
}

variable "USER_PASSWORD" {
  description = "Runner container default user password."
  type        = string
  sensitive   = true
}
