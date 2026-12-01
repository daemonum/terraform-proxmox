output "vm_names" {
  value = proxmox_virtual_environment_vm.vm[*].name
}

output "vm_ids" {
  value = proxmox_virtual_environment_vm.vm[*].vm_id
}
