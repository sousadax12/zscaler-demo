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

variable "zscaler_cloud" {
  description = "Zscaler cloud (dummy parameter)"
  type        = string
}

variable "zscaler_api_key" {
  description = "Zscaler API key (dummy parameter)"
  type        = string
  sensitive   = true
}

variable "enrollment_cert" {
  description = "Enrollment certificate (dummy parameter)"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}