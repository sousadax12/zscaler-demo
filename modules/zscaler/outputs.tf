output "app_connector_secret" {
  description = "Secret key for app connector (dummy)"
  value       = random_password.app_connector_secret.result
  sensitive   = true
}

output "provisioning_key_name" {
  description = "Name of the provisioning key"
  value       = local.provisioning_key_name
}

output "connector_group_id" {
  description = "ID of the connector group (dummy)"
  value       = local.zscaler_config.connector_group_id
}

output "zscaler_cloud" {
  description = "Zscaler cloud name"
  value       = var.zscaler_cloud
}

output "broker_endpoints" {
  description = "Zscaler broker endpoints (dummy)"
  value       = local.zscaler_config.broker_endpoints
}

output "config_params" {
  description = "Zscaler configuration parameters (dummy)"
  value       = local.zscaler_config.config_params
}