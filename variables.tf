variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "zscaler-demo"
}

variable "environment" {
  description = "Environment name (prod or dr)"
  type        = string
  validation {
    condition     = contains(["prod", "dr"], var.environment)
    error_message = "Environment must be either 'prod' or 'dr'."
  }
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
}

variable "app_connector_subnet_prefix" {
  description = "Subnet prefix for app connectors"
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

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "zscaler_cloud" {
  description = "Zscaler cloud name (dummy parameter)"
  type        = string
  default     = "zscaler-cloud"
}

variable "zscaler_api_key" {
  description = "Zscaler API key (dummy parameter)"
  type        = string
  sensitive   = true
  default     = "dummy-api-key"
}

variable "zscaler_enrollment_cert" {
  description = "Zscaler enrollment certificate (dummy parameter)"
  type        = string
  default     = "dummy-cert"
}