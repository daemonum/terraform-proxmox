data "sops_file" "secrets" {
  source_file = "${path.root}/../../.secrets.sops.json"
}

data "talos_machine_configuration" "node" {
  for_each = local.talos_nodes

  cluster_name       = "naberius"
  machine_type       = each.value.machine_type
  cluster_endpoint   = "https://${local.kubernetes_api_vip}:6443"
  talos_version      = local.talos_version
  kubernetes_version = local.kubernetes_version
  machine_secrets    = talos_machine_secrets.cluster.machine_secrets

  config_patches = [
    yamlencode({
      apiVersion = "v1alpha1"
      kind       = "UnattendedInstallConfig"

      installer = {
        image = each.value.installer_image
      }

      provisioning = {
        diskSelector = {
          match = "disk.dev_path == \"${local.install_disk}\""
        }
        wipe = false
      }
    }),

    yamlencode({
      machine = {
        network = {
          interfaces = [
            merge(
              {
                deviceSelector = {
                  physical = true
                }
                addresses = [each.value.address]
                routes = [
                  {
                    network = "0.0.0.0/0"
                    gateway = local.base_settings.network_gateway
                  }
                ]
              },
              each.value.machine_type == "controlplane" ? {
                vip = {
                  ip = local.kubernetes_api_vip
                }
              } : {}
            )
          ]
        }
      }
    })
  ]
}

