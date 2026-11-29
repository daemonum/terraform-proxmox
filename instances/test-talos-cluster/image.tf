resource "proxmox_virtual_environment_download_file" "talos_image" {
  for_each = local.base_hosts

  content_type = "import"
  datastore_id = "local"
  node_name    = each.key
  url          = local.talos_image_url
  file_name    = local.talos_image_name
  overwrite    = false
}

resource "proxmox_virtual_environment_download_file" "talos_image_gpu" {
  for_each = local.gpu_hosts

  content_type = "import"
  datastore_id = "local"
  node_name    = each.key
  url          = local.talos_image_url_gpu
  file_name    = local.talos_image_name_gpu
  overwrite    = false
}
