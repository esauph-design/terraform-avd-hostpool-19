output "host_pool_id" {
  value = azurerm_virtual_desktop_host_pool.host_pool.id
}

output "workspace_id" {
  value = azurerm_virtual_desktop_workspace.workspace.id
}

output "application_group_id" {
  value = azurerm_virtual_desktop_application_group.application_group.id
}
output "host_pool_name" {
  description = "Name of the AVD host pool"
  value       = azurerm_virtual_desktop_host_pool.host_pool.name
}

output "resource_group_name" {
  description = "Resource group containing the AVD host pool"
  value       = azurerm_virtual_desktop_host_pool.host_pool.resource_group_name
}
output "resource_group_id" {
  description = "Resource ID of the AVD resource group"
  value       = data.azurerm_resource_group.resource_group.id
}