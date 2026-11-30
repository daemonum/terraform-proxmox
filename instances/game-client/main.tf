module "game-client" {
  source   = "../../modules/proxmox-vm"
  settings = local.settings
  nodes    = local.nodes
}
