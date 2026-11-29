module "test-k8s01-cp" {
  source     = "../../modules/proxmox-vm"
  nodes      = local.test_cp_nodes
  settings   = local.test_cp_settings
  depends_on = [proxmox_virtual_environment_download_file.talos_image]
}

module "test-k8s01-wk" {
  source     = "../../modules/proxmox-vm"
  nodes      = local.test_wk_nodes
  settings   = local.test_wk_settings
  depends_on = [proxmox_virtual_environment_download_file.talos_image]
}

module "test-k8s01-wk-gpu" {
  source     = "../../modules/proxmox-vm"
  nodes      = local.test_wk_gpu_nodes
  settings   = local.test_wk_gpu_settings
  depends_on = [proxmox_virtual_environment_download_file.talos_image_gpu]
}
