variable "user_name" {
  description = "Game server default OS user."
  type        = string
}

variable "network_gateway" {
  description = "Game server default gateway."
  type        = string
}

variable "game_ips" {
  description = "Game server static IP address(es)."
  type        = string
}

variable "ssh_servers_public_key" {
  description = "Game server default user SSH public key."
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
  description = "Game server default user password."
  type        = string
  sensitive   = true
}
