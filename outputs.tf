# output "storage_account_name" {
#   value = azurerm_storage_account.storage_account.name
output "host_pool_id" {
  value = azurerm_virtual_desktop_host_pool.host_pool.id
}

output "workspace_id" {
  value = azurerm_virtual_desktop_workspace.workspace.id
}

output "application_group_id" {
  value = azurerm_virtual_desktop_application_group.application_group.id
}