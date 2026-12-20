output "vm_names" {
  description = "Created VM names, in nodes order."
  value       = proxmox_virtual_environment_vm.vm[*].name
}

output "vm_ids" {
  description = "Created VM VMIDs, in nodes order."
  value       = proxmox_virtual_environment_vm.vm[*].vm_id
}
