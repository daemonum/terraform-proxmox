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