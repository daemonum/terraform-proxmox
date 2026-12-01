module "naberius_control" {
  source   = "../../modules/proxmox-vm"
  nodes    = local.control_nodes
  settings = local.control_settings
}

module "naberius_worker" {
  source   = "../../modules/proxmox-vm"
  nodes    = local.worker_nodes
  settings = local.worker_settings
}

# module "naberius_worker_gpu" {
#   source     = "../../modules/proxmox-vm"
#   nodes      = local.worker_gpu_nodes
#   settings   = local.worker_gpu_settings
# }
