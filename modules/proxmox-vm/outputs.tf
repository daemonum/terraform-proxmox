output "vm_names" {
  description = "Names of the created VMs, in var.nodes order."
  value       = proxmox_virtual_environment_vm.vm[*].name
}

output "vm_ids" {
  description = "Proxmox VMIDs of the created VMs, in var.nodes order."
  value       = proxmox_virtual_environment_vm.vm[*].vm_id
}
