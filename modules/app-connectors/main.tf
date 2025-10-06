resource "azurerm_network_security_group" "app_connectors" {
  name                = "${var.project_name}-app-connector-nsg-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_network_security_rule" "allow_ssh" {
  name                        = "AllowSSH"
  priority                    = 1001
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "22"
  source_address_prefix      = "*"
  destination_address_prefix = "*"
  resource_group_name        = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.app_connectors.name
}

resource "azurerm_network_security_rule" "allow_zscaler_broker" {
  name                        = "AllowZscalerBroker"
  priority                    = 1002
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range          = "*"
  destination_port_ranges    = ["443", "9090"]
  source_address_prefix      = "*"
  destination_address_prefix = "Internet"
  resource_group_name        = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.app_connectors.name
}

resource "azurerm_public_ip" "lb" {
  name                = "${var.project_name}-lb-pip-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                = "Standard"
  tags               = var.tags
}

resource "azurerm_lb" "app_connectors" {
  name                = "${var.project_name}-lb-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                = "Standard"
  tags               = var.tags

  frontend_ip_configuration {
    name                 = "PublicIPAddress"
    public_ip_address_id = azurerm_public_ip.lb.id
  }
}

resource "azurerm_lb_backend_address_pool" "app_connectors" {
  name            = "app-connector-pool"
  loadbalancer_id = azurerm_lb.app_connectors.id
}

resource "azurerm_lb_probe" "app_connectors" {
  name            = "app-connector-health"
  loadbalancer_id = azurerm_lb.app_connectors.id
  protocol        = "Tcp"
  port            = 22
  interval_in_seconds = 15
  number_of_probes    = 2
}

resource "azurerm_lb_rule" "app_connectors" {
  name                           = "app-connector-rule"
  loadbalancer_id                = azurerm_lb.app_connectors.id
  protocol                       = "Tcp"
  frontend_port                  = 443
  backend_port                   = 443
  frontend_ip_configuration_name = "PublicIPAddress"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.app_connectors.id]
  probe_id                       = azurerm_lb_probe.app_connectors.id
}

resource "azurerm_lb_nat_pool" "ssh" {
  name                           = "ssh-nat-pool"
  resource_group_name            = var.resource_group_name
  loadbalancer_id                = azurerm_lb.app_connectors.id
  protocol                       = "Tcp"
  frontend_port_start            = 50000
  frontend_port_end              = 50119
  backend_port                   = 22
  frontend_ip_configuration_name = "PublicIPAddress"
}

resource "azurerm_ssh_public_key" "app_connectors" {
  name                = "${var.project_name}-ssh-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  public_key          = tls_private_key.app_connectors.public_key_openssh
  tags                = var.tags
}

resource "tls_private_key" "app_connectors" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

locals {
  cloud_init_content = templatefile("${path.module}/cloud-init.yaml", {
    app_connector_secret  = var.app_connector_secret
    provisioning_key_name = var.provisioning_key_name
    environment          = var.environment
  })
}

resource "azurerm_linux_virtual_machine_scale_set" "app_connectors" {
  name                = "${var.project_name}-vmss-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                = var.vmss_instance_sku
  instances          = var.vmss_instance_count_min
  admin_username     = var.admin_username
  custom_data        = base64encode(local.cloud_init_content)
  overprovision      = false
  tags              = var.tags

  admin_ssh_key {
    username   = var.admin_username
    public_key = tls_private_key.app_connectors.public_key_openssh
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "Premium_LRS"
    caching             = "ReadWrite"
  }

  network_interface {
    name                      = "app-connector-nic"
    primary                   = true
    network_security_group_id = azurerm_network_security_group.app_connectors.id

    ip_configuration {
      name                                   = "internal"
      primary                                = true
      subnet_id                              = var.subnet_id
      load_balancer_backend_address_pool_ids = [azurerm_lb_backend_address_pool.app_connectors.id]
      load_balancer_inbound_nat_rules_ids    = [azurerm_lb_nat_pool.ssh.id]
    }
  }

  identity {
    type = "SystemAssigned"
  }

  automatic_os_upgrade_policy {
    enable_automatic_os_upgrade = true
    disable_automatic_rollback  = false
  }

  health_probe_id = azurerm_lb_probe.app_connectors.id
  upgrade_mode    = "Automatic"

  lifecycle {
    ignore_changes = [instances]
  }
}

resource "azurerm_monitor_autoscale_setting" "app_connectors" {
  name                = "${var.project_name}-autoscale-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  target_resource_id  = azurerm_linux_virtual_machine_scale_set.app_connectors.id
  tags                = var.tags

  profile {
    name = "default"

    capacity {
      default = var.vmss_instance_count_min
      minimum = var.vmss_instance_count_min
      maximum = var.vmss_instance_count_max
    }

    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_linux_virtual_machine_scale_set.app_connectors.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "GreaterThan"
        threshold          = 75
      }

      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }

    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_linux_virtual_machine_scale_set.app_connectors.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT10M"
        time_aggregation   = "Average"
        operator           = "LessThan"
        threshold          = 25
      }

      scale_action {
        direction = "Decrease"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }
  }

  notification {
    email {
      send_to_subscription_administrator    = false
      send_to_subscription_co_administrator = false
    }
  }
}