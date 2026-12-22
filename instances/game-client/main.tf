moved {
  from = module.game-client
  to   = module.game_client
}

module "game_client" {
  source   = "../../modules/proxmox-vm"
  settings = local.settings
  nodes    = local.nodes
}
