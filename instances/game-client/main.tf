# Deploy the game client VM.
module "game-client" {
  source   = "../../modules/proxmox-vm"
  settings = local.settings
  nodes    = local.nodes
}
