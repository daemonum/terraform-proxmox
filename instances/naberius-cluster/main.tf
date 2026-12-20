# Control-plane VMs.
module "naberius_control" {
  source   = "../../modules/proxmox-vm"
  nodes    = local.control_nodes
  settings = local.control_settings
  # Wait for the Talos ISO download before creating the VMs.
  depends_on = [
    proxmox_download_file.talos_iso
  ]
}

# Worker VMs.
module "naberius_worker" {
  source   = "../../modules/proxmox-vm"
  nodes    = local.worker_nodes
  settings = local.worker_settings
  # Wait for the Talos ISO download before creating the VMs.
  depends_on = [
    proxmox_download_file.talos_iso
  ]
}

# module "naberius_worker_gpu" {
#   source     = "../../modules/proxmox-vm"
#   nodes      = local.worker_gpu_nodes
#   settings   = local.worker_gpu_settings    
#  depends_on = [
#     proxmox_download_file.talos_nvidia_iso
#   ]
# }
