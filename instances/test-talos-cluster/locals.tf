locals {
  talos_version    = "1.13.5"
  schematic_id     = data.vault_kv_secret_v2.omni.data["schematic_id"]
  talos_image_url  = "https://factory.talos.dev/image/${local.schematic_id}/${local.talos_version}/nocloud-amd64.raw"
  talos_image_name = "talos-${local.talos_version}-nocloud-amd64.raw"

  schematic_id_gpu     = data.vault_kv_secret_v2.omni.data["schematic_id_gpu"]
  talos_image_url_gpu  = "https://factory.talos.dev/image/${local.schematic_id_gpu}/${local.talos_version}/nocloud-amd64.raw"
  talos_image_name_gpu = "talos-${local.talos_version}-nocloud-amd64-gpu.raw"

  test_cp_nodes = [
    { target_node = "pve-01", vm_id = 1501, hostname_suffix = "cp01" },
    { target_node = "pve-02", vm_id = 1502, hostname_suffix = "cp02" },
    { target_node = "pve-03", vm_id = 1503, hostname_suffix = "cp03" },
  ]

  test_wk_nodes = [
    { target_node = "pve-01", vm_id = 1511, hostname_suffix = "wk01" },
    { target_node = "pve-02", vm_id = 1512, hostname_suffix = "wk02" },
    { target_node = "pve-03", vm_id = 1513, hostname_suffix = "wk03" },
  ]

  test_wk_gpu_nodes = [
    { target_node = "pve-gpu-01", vm_id = 1514, hostname_suffix = "wk04" },
  ]

  base_hosts = toset([for n in concat(local.test_cp_nodes, local.test_wk_nodes) : n.target_node])
  gpu_hosts  = toset([for n in local.test_wk_gpu_nodes : n.target_node])

  common_settings = {
    hostname_prefix = "test-k8s01-"
    network_gateway = data.vault_kv_secret_v2.servers.data["network_gateway"]

    efi_disk = {
      datastore         = "local-zfs"
      pre_enrolled_keys = false
    }
  }

  test_cp_settings = merge(local.common_settings, {
    description = "kubernetes production control plane node (talos)"
    tags        = ["k8s", "prod", "control-plane", "talos"]
    cpu_cores   = 4
    memory_mb   = 16384
    network_ips = jsondecode(data.vault_kv_secret_v2.test-k8s01.data["test-k8s01_cp_ips"])

    disks = [
      { datastore = "local-zfs", slot = "virtio0", size_gb = 100, file_id = "local:import/${local.talos_image_name}" }
    ]
  })

  test_wk_settings = merge(local.common_settings, {
    description = "kubernetes production worker node (talos)"
    tags        = ["k8s", "prod", "worker", "talos"]
    cpu_cores   = 8
    memory_mb   = 32768
    network_ips = jsondecode(data.vault_kv_secret_v2.test-k8s01.data["test-k8s01_wk_ips"])

    disks = [
      { datastore = "local-zfs", slot = "virtio0", size_gb = 100, file_id = "local:import/${local.talos_image_name}" },
      { datastore = "local-zfs", slot = "virtio1", size_gb = 900 },
    ]
  })

  test_wk_gpu_settings = merge(local.common_settings, {
    description = "kubernetes production gpu worker node (talos)"
    tags        = ["k8s", "prod", "worker", "gpu", "talos"]
    cpu_cores   = 4
    memory_mb   = 16384
    network_ips = [data.vault_kv_secret_v2.test-k8s01.data["test-k8s01_gpu_ips"]]

    disks = [
      { datastore = "local-zfs", slot = "virtio0", size_gb = 100, file_id = "local:import/${local.talos_image_name_gpu}" },
      { datastore = "local-zfs", slot = "virtio1", size_gb = 400 },
    ]

    pci_devices = [{
      id     = "0000:01:00"
      pcie   = true
      rombar = true
    }]
  })
}
