variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for app connectors"
  type        = string
}

variable "vmss_instance_count_min" {
  description = "Minimum number of VMSS instances"
  type        = number
  default     = 2
}

variable "vmss_instance_count_max" {
  description = "Maximum number of VMSS instances"
  type        = number
  default     = 5
}

variable "vmss_instance_sku" {
  description = "SKU for VMSS instances"
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Admin username for VMs"
  type        = string
  default     = "azureuser"
}

variable "app_connector_secret" {
  description = "App connector secret from Zscaler module"
  type        = string
  sensitive   = true
}

variable "provisioning_key_name" {
  description = "Provisioning key name from Zscaler module"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}