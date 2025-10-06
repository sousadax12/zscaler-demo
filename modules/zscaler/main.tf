terraform {
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

# Generate a fake app connector secret key
resource "random_password" "app_connector_secret" {
  length  = 32
  special = true
  upper   = true
  lower   = true
  numeric = true
}

# Generate a provisioning key name
resource "random_id" "provisioning_key" {
  byte_length = 8
}

# Dummy null resource to simulate Zscaler API calls
resource "null_resource" "zscaler_config" {
  triggers = {
    environment     = var.environment
    zscaler_cloud   = var.zscaler_cloud
    api_key_hash    = md5(var.zscaler_api_key)
    enrollment_cert = md5(var.enrollment_cert)
  }

  provisioner "local-exec" {
    command = "echo 'Simulating Zscaler API configuration for environment: ${var.environment}'"
  }
}

# Local values to simulate Zscaler configuration response
locals {
  provisioning_key_name = "zsc-key-${var.environment}-${random_id.provisioning_key.hex}"

  # Simulated Zscaler configuration
  zscaler_config = {
    cloud              = var.zscaler_cloud
    enrollment_status  = "active"
    connector_group_id = "dummy-connector-group-${var.environment}"
    policy_id          = "dummy-policy-${var.environment}"

    # Dummy endpoints (not real)
    broker_endpoints = [
      "broker1.${var.zscaler_cloud}.zscaler.net",
      "broker2.${var.zscaler_cloud}.zscaler.net"
    ]

    # Configuration parameters that would normally come from Zscaler API
    config_params = {
      mtunnel_enabled     = true
      broker_port         = 9090
      health_check_interval = 60
      log_level           = "info"
    }
  }
}