module "k8s-naberius-control" {
  source     = "../../modules/proxmox-vm"
  nodes      = local.control_nodes
  settings   = local.control_settings
  depends_on = [proxmox_virtual_environment_download_file.talos_image]
}

module "k8s-naberius-worker" {
  source     = "../../modules/proxmox-vm"
  nodes      = local.worker_nodes
  settings   = local.worker_settings
  depends_on = [proxmox_virtual_environment_download_file.talos_image]
}

module "k8s-naberius-worker-gpu" {
  source     = "../../modules/proxmox-vm"
  nodes      = local.worker_gpu_nodes
  settings   = local.worker_gpu_settings
  depends_on = [proxmox_virtual_environment_download_file.talos_image_gpu]
}
