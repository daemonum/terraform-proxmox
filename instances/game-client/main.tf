module "game" {
  source   = "../../modules/proxmox-vm"
  settings = local.game_settings
  nodes    = local.game_node
}
