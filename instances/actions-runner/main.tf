# Deploy the actions runner container.
module "actions-runner" {
  source   = "../../modules/proxmox-lxc"
  settings = local.settings
  nodes    = local.nodes
}
