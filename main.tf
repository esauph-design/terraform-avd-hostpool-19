# module "networking" {
#   source                      = "./modules/networking"
#   resource_group_name         = var.resource_group_name
#   location                    = var.location
#   tags                        = var.tags
#   virtual_network_name        = var.virtual_network_name
#   address_space               = var.address_space
#   network_security_group_name = var.network_security_group_name
#   subnets                     = var.subnets
#   security_rules              = var.security_rules
# }
# resource "azurerm_resource_group" "resource_group" {
#   name     = var.resource_group_name
#   location = var.location
#   tags     = var.tags
# }
resource "azurerm_virtual_desktop_host_pool" "host_pool" {
  name                 = var.host_pool_name
  location             = data.azurerm_resource_group.resource_group.location
  resource_group_name  = data.azurerm_resource_group.resource_group.name
  type                 = var.host_pool_type
  load_balancer_type   = var.load_balancer_type
  friendly_name        = var.friendly_name
  validate_environment = var.validate_environment
  start_vm_on_connect  = var.start_vm_on_connect
  tags                 = var.tags
}

resource "azurerm_virtual_desktop_application_group" "application_group" {
  name                = var.application_group_name
  location            = data.azurerm_resource_group.resource_group.location
  resource_group_name = data.azurerm_resource_group.resource_group.name
  type                = var.application_group_type
  host_pool_id        = azurerm_virtual_desktop_host_pool.host_pool.id
  friendly_name       = var.application_group_friendly_name
  description         = var.application_group_description
  tags                = var.tags
}
resource "azurerm_virtual_desktop_workspace" "workspace" {
  name                = var.workspace_name
  location            = data.azurerm_resource_group.resource_group.location
  resource_group_name = data.azurerm_resource_group.resource_group.name
  friendly_name       = var.workspace_friendly_name
  description         = var.workspace_description
  tags                = var.tags
}
resource "azurerm_virtual_desktop_workspace_application_group_association" "application_group_association" {
  workspace_id         = azurerm_virtual_desktop_workspace.workspace.id
  application_group_id = azurerm_virtual_desktop_application_group.application_group.id
}
