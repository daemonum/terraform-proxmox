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
  description = "Static IP address assigned to the runner container."
  type        = string
}

variable "NETWORK_GATEWAY" {
  description = "Default gateway for the runner container's network interface."
  type        = string
}

variable "SSH_SERVERS_PUBLIC_KEY" {
  description = "SSH public key installed for the default user on the runner container."
  type        = string
}

variable "USER_PASSWORD" {
  description = "Password for the default user account on the runner container."
  type        = string
  sensitive   = true
}
