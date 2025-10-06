output "vmss_id" {
  description = "ID of the VM Scale Set"
  value       = azurerm_linux_virtual_machine_scale_set.app_connectors.id
}

output "vmss_principal_id" {
  description = "Principal ID of the VMSS managed identity"
  value       = azurerm_linux_virtual_machine_scale_set.app_connectors.identity[0].principal_id
}

output "load_balancer_ip" {
  description = "Public IP address of the load balancer"
  value       = azurerm_public_ip.lb.ip_address
}

output "ssh_private_key" {
  description = "Private SSH key for accessing VMSS instances"
  value       = tls_private_key.app_connectors.private_key_pem
  sensitive   = true
}

output "nsg_id" {
  description = "ID of the Network Security Group"
  value       = azurerm_network_security_group.app_connectors.id
}

output "autoscale_id" {
  description = "ID of the autoscale setting"
  value       = azurerm_monitor_autoscale_setting.app_connectors.id
}

output "ssh_connection_info" {
  description = "SSH connection information for VMSS instances"
  value = {
    load_balancer_ip = azurerm_public_ip.lb.ip_address
    ssh_port_start   = 50000
    username         = var.admin_username
    first_vm_command = "ssh -i private_key.pem ${var.admin_username}@${azurerm_public_ip.lb.ip_address} -p 50000"
  }
}