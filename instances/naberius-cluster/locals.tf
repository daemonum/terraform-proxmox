locals {
  control_nodes = [
    { target_node = "bael", vm_id = 1101, hostname_suffix = "cp-01" },
    { target_node = "beleth", vm_id = 1102, hostname_suffix = "cp-02" },
    { target_node = "belial", vm_id = 1103, hostname_suffix = "cp-03" },
  ]

  worker_nodes = [
    { target_node = "bael", vm_id = 1111, hostname_suffix = "wk-01" },
    { target_node = "beleth", vm_id = 1112, hostname_suffix = "wk-02" },
    { target_node = "belial", vm_id = 1113, hostname_suffix = "wk-03" },
  ]

  worker_gpu_nodes = [
    { target_node = "paimon", vm_id = 1114, hostname_suffix = "wk-04" },
  ]

  base_settings = {
    hostname_prefix = "naberius-"
    network_gateway = data.sops_file.secrets.data["network_gateway"]
    boot_order      = ["virtio0", "ide2"]

    # q35 only exposes ide0 and ide2. Keep the NoCloud configuration drive on
    # ide0 so the Talos installation ISO can use ide2.
    initialization_interface = "ide0"

    efi_disk = {
      datastore         = "local-zfs"
      pre_enrolled_keys = false
    }
  }

  control_settings = merge(local.base_settings, {
    description = "Naberius Kubernetes cluster — Talos Linux control plane"
    tags        = ["k8s", "production", "control", "talos"]
    cpu_cores   = 4
    memory_mb   = 16384
    cdrom = {
      file_id   = proxmox_virtual_environment_download_file.talos_iso[each.value.target_node].id
      interface = "ide2"
    }
    network_ip_addr = [
      for index in range(length(local.control_nodes)) :
      data.sops_file.secrets.data["control_ip_address.${index}"]
    ]

    disks = [
      { datastore = "local-zfs", slot = "virtio0", size_gb = 100 }
    ]
  })

  worker_settings = merge(local.base_settings, {
    description = "Naberius Kubernetes cluster — Talos Linux worker node"
    tags        = ["k8s", "production", "worker", "talos"]
    cpu_cores   = 8
    memory_mb   = 32768
    cdrom = {
      file_id   = proxmox_virtual_environment_download_file.talos_iso[each.value.target_node].id
      interface = "ide2"
    }
    network_ip_addr = [
      for index in range(length(local.worker_nodes)) :
      data.sops_file.secrets.data["worker_ip_address.${index}"]
    ]

    disks = [
      { datastore = "local-zfs", slot = "virtio0", size_gb = 100 },
      { datastore = "local-zfs", slot = "virtio1", size_gb = 900 },
    ]
  })

  worker_gpu_settings = merge(local.base_settings, {
    description = "Naberius Kubernetes cluster — Talos Linux worker node; NVIDIA GPU support"
    tags        = ["k8s", "production", "worker", "gpu", "talos"]
    cpu_cores   = 4
    memory_mb   = 16384
    cdrom = {
      file_id   = proxmox_virtual_environment_download_file.talos_nvidia_iso[each.value.target_node].id
      interface = "ide2"
    }
    network_ip_addr = [
      data.sops_file.secrets.data["worker_gpu_ip_address"]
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

  talos_version          = data.sops_file.secrets.data["talos_version"]
  kubernetes_version     = data.sops_file.secrets.data["kubernetes_version"]
  talos_schematic        = data.sops_file.secrets.data["talos_schematic"]
  talos_nvidia_schematic = data.sops_file.secrets.data["talos_nvidia_schematic"]
  kubernetes_api_vip     = data.sops_file.secrets.data["kubernetes_api_vip"]
  install_disk           = data.sops_file.secrets.data["install_disk"]

  talos_hosts = toset([
    for node in concat(local.control_nodes, local.worker_nodes) :
    node.target_node
  ])

  talos_hosts_gpu = toset([
    for node in local.worker_gpu_nodes :
    node.target_node
  ])

  control_talos_config = {
    for index, node in local.control_nodes :
    node.hostname_suffix => {
      ip              = split("/", local.control_settings.network_ip_addr[index])[0]
      address         = local.control_settings.network_ip_addr[index]
      hostname        = "${local.base_settings.hostname_prefix}${node.hostname_suffix}"
      machine_type    = "controlplane"
      installer_image = "factory.talos.dev/metal-installer/${local.talos_schematic}:${local.talos_version}"
    }
  }

  worker_talos_config = {
    for index, node in local.worker_nodes :
    node.hostname_suffix => {
      ip              = split("/", local.worker_settings.network_ip_addr[index])[0]
      address         = local.worker_settings.network_ip_addr[index]
      hostname        = "${local.base_settings.hostname_prefix}${node.hostname_suffix}"
      machine_type    = "worker"
      installer_image = "factory.talos.dev/metal-installer/${local.talos_schematic}:${local.talos_version}"
    }
  }

  worker_gpu_talos_config = {
    for index, node in local.worker_gpu_nodes :
    node.hostname_suffix => {
      ip              = split("/", local.worker_gpu_settings.network_ip_addr[index])[0]
      address         = local.worker_gpu_settings.network_ip_addr[index]
      hostname        = "${local.base_settings.hostname_prefix}${node.hostname_suffix}"
      machine_type    = "worker"
      installer_image = "factory.talos.dev/metal-installer/${local.talos_nvidia_schematic}:${local.talos_version}"
    }
  }

  talos_nodes = merge(
    local.control_talos_config,
    local.worker_talos_config,
    local.worker_gpu_talos_config
  )
}
