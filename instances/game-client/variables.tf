variable "user_name" {
  description = "Default OS user account created on the game server."
  type        = string
}

variable "network_gateway" {
  description = "Default gateway for the game server's network interface."
  type        = string
}

variable "game_ips" {
  description = "Static IP address(es) assigned to the game server."
  type        = string
}

variable "ssh_servers_public_key" {
  description = "SSH public key installed for the default user on the game server."
  type        = string
}

variable "proxmox_url" {
  description = "Proxmox API endpoint."
  type        = string
}

variable "proxmox_id" {
  description = "Proxmox API token ID."
  type        = string
}

variable "proxmox_secret" {
  description = "Proxmox API token secret."
  type        = string
  sensitive   = true
}

variable "user_password" {
  description = "Password for the default user account on the game server."
  type        = string
  sensitive   = true
}
