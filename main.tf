locals {
  environment = terraform.workspace == "default" ? var.environment : terraform.workspace

  common_tags = merge(
    var.tags,
    {
      Environment = local.environment
      ManagedBy   = "Terraform"
      Project     = var.project_name
      Workspace   = terraform.workspace
    }
  )
}

resource "azurerm_resource_group" "main" {
  name     = "${var.resource_group_name}-${local.environment}"
  location = var.location
  tags     = local.common_tags
}

resource "azurerm_virtual_network" "main" {
  name                = "${var.project_name}-vnet-${local.environment}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = var.vnet_address_space
  tags                = local.common_tags
}

resource "azurerm_subnet" "app_connectors" {
  name                 = "app-connectors"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [var.app_connector_subnet_prefix]
}

module "zscaler" {
  source = "./modules/zscaler"

  environment          = local.environment
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  zscaler_cloud       = var.zscaler_cloud
  zscaler_api_key     = var.zscaler_api_key
  enrollment_cert     = var.zscaler_enrollment_cert
  tags                = local.common_tags
}

module "app_connectors" {
  source = "./modules/app-connectors"

  project_name             = var.project_name
  environment             = local.environment
  location                = azurerm_resource_group.main.location
  resource_group_name     = azurerm_resource_group.main.name
  subnet_id               = azurerm_subnet.app_connectors.id
  vmss_instance_count_min = var.vmss_instance_count_min
  vmss_instance_count_max = var.vmss_instance_count_max
  vmss_instance_sku       = var.vmss_instance_sku
  admin_username          = var.admin_username
  app_connector_secret    = module.zscaler.app_connector_secret
  provisioning_key_name   = module.zscaler.provisioning_key_name
  tags                    = local.common_tags

  depends_on = [module.zscaler]
}