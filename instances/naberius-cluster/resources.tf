resource "proxmox_download_file" "talos_iso" {
  for_each     = local.talos_hosts
  file_name    = "talos-nocloud-amd64.iso"
  content_type = "iso"
  datastore_id = "local"
  node_name    = each.key
  overwrite    = false

  url = "https://factory.talos.dev/image/${local.talos_schematic}/${local.talos_version}/nocloud-amd64.iso"
}

resource "proxmox_download_file" "talos_nvidia_iso" {
  for_each     = local.talos_hosts_gpu
  file_name    = "talos-nvidia-nocloud-amd64.iso"
  content_type = "iso"
  datastore_id = "local"
  node_name    = each.key
  overwrite    = false

  url = "https://factory.talos.dev/image/${local.talos_nvidia_schematic}/${local.talos_version}/nocloud-amd64.iso"
}

resource "talos_machine_secrets" "cluster" {
  talos_version = local.talos_version
}

resource "talos_machine_configuration_apply" "control_plane" {
  for_each = local.control_talos_config

  node                        = each.value.ip
  client_configuration        = talos_machine_secrets.cluster.client_configuration
  machine_configuration_input = data.talos_machine_configuration.node[each.key].machine_configuration
}

resource "talos_cluster" "cluster" {
  node     = local.control_talos_config["cp-01"].ip
  endpoint = local.control_talos_config["cp-01"].ip

  client_configuration = talos_machine_secrets.cluster.client_configuration
  kubernetes_version   = local.kubernetes_version
  control_plane_nodes  = [for node in values(local.control_talos_config) : node.ip]

  depends_on = [
    talos_machine_configuration_apply.control_plane
  ]
}

resource "talos_machine_configuration_apply" "workers" {
  for_each = local.worker_talos_config

  node                        = each.value.ip
  client_configuration        = talos_machine_secrets.cluster.client_configuration
  machine_configuration_input = data.talos_machine_configuration.node[each.key].machine_configuration

  depends_on = [
    talos_cluster.cluster
  ]
}