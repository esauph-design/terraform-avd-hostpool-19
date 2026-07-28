data "terraform_remote_state" "network" {

  backend = "azurerm"

  config = {

    resource_group_name  = "rg-tfstate"
    storage_account_name = "sttfstateesau12345"
    container_name       = "tfstate"
    key                  = "terraform-networking-module-17.tfstate"

  }

}
data "azurerm_resource_group" "resource_group" {
  name = data.terraform_remote_state.network.outputs.resource_group_name

}