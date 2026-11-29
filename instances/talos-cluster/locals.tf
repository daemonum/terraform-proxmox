locals {
  talos_schematic_data = jsondecode(
    file("${path.root}/.runtime/omni-schematic-ids.json")
  )

  talos_version    = local.talos_schematic_data["talos_version"]
  schematic_id     = local.talos_schematic_data["schematics"]["standard"]
  talos_image_url  = "https://factory.talos.dev/image/${local.schematic_id}/${local.talos_version}/nocloud-amd64.iso"
  talos_image_name = "talos-${local.talos_version}-${local.schematic_id}-nocloud-amd64.iso"

  schematic_id_gpu     = local.talos_schematic_data["schematics"]["nvidia"]
  talos_image_url_gpu  = "https://factory.talos.dev/image/${local.schematic_id_gpu}/${local.talos_version}/nocloud-amd64.iso"
  talos_image_name_gpu = "talos-${local.talos_version}-${local.schematic_id_gpu}-nocloud-amd64-gpu.iso"

  control_nodes = [
    { target_node = "bael", vm_id = 1101, hostname_suffix = "control-01" },
    { target_node = "beleth", vm_id = 1102, hostname_suffix = "control-02" },
    { target_node = "belial", vm_id = 1103, hostname_suffix = "control-03" },
  ]

  worker_nodes = [
    { target_node = "bael", vm_id = 1111, hostname_suffix = "worker-01" },
    { target_node = "beleth", vm_id = 1112, hostname_suffix = "worker-02" },
    { target_node = "belial", vm_id = 1113, hostname_suffix = "worker-03" },
  ]

  worker_gpu_nodes = [
    { target_node = "paimon", vm_id = 1114, hostname_suffix = "worker-04" },
  ]

  base_hosts = toset([for n in concat(local.control_nodes, local.worker_nodes) : n.target_node])
  gpu_hosts  = toset([for n in local.worker_gpu_nodes : n.target_node])

  common_settings = {
    hostname_prefix = "naberius-"
    network_gateway = data.sops_file.servers.data["network_gateway"]
    boot_order      = ["virtio0", "ide2"]

    # q35 only exposes ide0 and ide2. Keep the NoCloud configuration drive on
    # ide0 so the Talos installation ISO can use ide2.
    initialization_interface = "ide0"

    efi_disk = {
      datastore         = "local-zfs"
      pre_enrolled_keys = false
    }
  }

  control_settings = merge(local.common_settings, {
    description = "kubernetes production control plane node (talos)"
    tags        = ["k8s", "prod", "control-plane", "talos"]
    cpu_cores   = 4
    memory_mb   = 16384
    cdrom = {
      file_id   = "local:iso/${local.talos_image_name}"
      interface = "ide2"
    }
    network_ip_addr = [
      for index in range(length(local.control_nodes)) :
      data.sops_file.k8s_naberius.data["naberius_control_ip_addresses.${index}"]
    ]

    disks = [
      { datastore = "local-zfs", slot = "virtio0", size_gb = 100 }
    ]
  })

  worker_settings = merge(local.common_settings, {
    description = "kubernetes production worker node (talos)"
    tags        = ["k8s", "prod", "worker", "talos"]
    cpu_cores   = 8
    memory_mb   = 32768
    cdrom = {
      file_id   = "local:iso/${local.talos_image_name}"
      interface = "ide2"
    }
    network_ip_addr = [
      for index in range(length(local.worker_nodes)) :
      data.sops_file.k8s_naberius.data["naberius_worker_ip_addresses.${index}"]
    ]

    disks = [
      { datastore = "local-zfs", slot = "virtio0", size_gb = 100 },
      { datastore = "local-zfs", slot = "virtio1", size_gb = 900 },
    ]
  })

  worker_gpu_settings = merge(local.common_settings, {
    description = "kubernetes production worker node (talos) gpu"
    tags        = ["k8s", "prod", "worker", "gpu", "talos"]
    cpu_cores   = 4
    memory_mb   = 16384
    cdrom = {
      file_id   = "local:iso/${local.talos_image_name_gpu}"
      interface = "ide2"
    }
    network_ip_addr = [
      data.sops_file.k8s_naberius.data["naberius_worker_gpu_ip_address"]
    ]

    disks = [
      { datastore = "local-zfs", slot = "virtio0", size_gb = 100 },
      { datastore = "local-zfs", slot = "virtio1", size_gb = 400 },
    ]

    # pci_devices = [{
    #   id     = "0000:01:00"
    #   pcie   = true
    #   rombar = true
    # }]
  })
}
