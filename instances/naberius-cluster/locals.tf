# Node lists and shared settings for the machine groups.
locals {
  # Control-plane node identities.
  control_nodes = [
    { target_node = "bael", vm_id = 1101, hostname_suffix = "cp-01" },
    { target_node = "beleth", vm_id = 1102, hostname_suffix = "cp-02" },
    { target_node = "belial", vm_id = 1103, hostname_suffix = "cp-03" },
  ]

  # Worker node identities.
  worker_nodes = [
    { target_node = "bael", vm_id = 1111, hostname_suffix = "wk-01" },
    { target_node = "beleth", vm_id = 1112, hostname_suffix = "wk-02" },
    { target_node = "belial", vm_id = 1113, hostname_suffix = "wk-03" },
  ]

  # GPU worker node identities.
  worker_gpu_nodes = [
    { target_node = "paimon", vm_id = 1114, hostname_suffix = "wk-04" },
  ]

  # Distinct target nodes that need the Talos ISO.
  talos_hosts = toset([
    for node in concat(local.control_nodes, local.worker_nodes) :
    node.target_node
  ])

  # Distinct target nodes that need the NVIDIA Talos ISO.
  talos_hosts_gpu = toset([
    for node in local.worker_gpu_nodes :
    node.target_node
  ])

  # Settings shared by every machine group; group profiles merge over this.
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

  # Control-plane settings merged over base_settings.
  control_settings = merge(local.base_settings, {
    description = "Naberius Kubernetes cluster — Talos Linux control plane"
    tags        = ["k8s", "production", "control", "talos"]
    cpu_cores   = 4
    memory_mb   = 16384
    cdrom = {
      file_id   = "local:iso/talos-nocloud-amd64.iso"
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

  # Worker settings merged over base_settings.
  worker_settings = merge(local.base_settings, {
    description = "Naberius Kubernetes cluster — Talos Linux worker node"
    tags        = ["k8s", "production", "worker", "talos"]
    cpu_cores   = 8
    memory_mb   = 32768
    cdrom = {
      file_id   = "local:iso/talos-nocloud-amd64.iso"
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

  # GPU worker settings merged over base_settings.
  worker_gpu_settings = merge(local.base_settings, {
    description = "Naberius Kubernetes cluster — Talos Linux worker node; NVIDIA GPU support"
    tags        = ["k8s", "production", "worker", "gpu", "talos"]
    cpu_cores   = 4
    memory_mb   = 16384
    cdrom = {
      file_id   = "local:iso/talos-nvidia-nocloud-amd64.iso"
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


}
