output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = azurerm_virtual_network.main.id
}

output "vmss_id" {
  description = "ID of the VM scale set"
  value       = module.app_connectors.vmss_id
}

output "vmss_principal_id" {
  description = "Principal ID of the VMSS managed identity"
  value       = module.app_connectors.vmss_principal_id
}

output "load_balancer_ip" {
  description = "IP address of the load balancer"
  value       = module.app_connectors.load_balancer_ip
}

output "app_connector_provisioning_key_name" {
  description = "Name of the app connector provisioning key"
  value       = module.zscaler.provisioning_key_name
}

output "workspace" {
  description = "Current Terraform workspace"
  value       = terraform.workspace
}

output "ssh_private_key" {
  description = "Private SSH key to access VMs (save to private_key.pem)"
  value       = module.app_connectors.ssh_private_key
  sensitive   = true
}

output "ssh_connection_info" {
  description = "SSH connection information"
  value       = module.app_connectors.ssh_connection_info
}