variable "resource_group_name" {
  type = string
}
variable "location" {
  type = string
}
variable "tags"{
  type = map(string)
}
variable "host_pool_name" {
  type = string
}
variable "friendly_name" {
  type = string
}
variable "host_pool_type" {
  type = string
}
variable "load_balancer_type" {
  type = string
}
variable "start_vm_on_connect" {
  type = bool
}
variable "validate_environment" {
  type = bool
}
variable "application_group_name" {
  type = string
}
variable "application_group_type" {
  type = string
}
variable "application_group_friendly_name" {
  type = string
}
variable "application_group_description" {
  type = string
}
variable "workspace_name" {
  type = string
}
variable "workspace_friendly_name" {
  type = string
}
variable "workspace_description" {
  type = string
}

# variable "virtual_network_name" {
#   type = string
# }
# variable "address_space" {
#   type = list(string)
# }
# variable "network_security_group_name" {
#   type = string
# }
# variable "subnets" {
#   type = map(object(
#     {
#       address_prefix = string
#     }
#     )
#   )
# }
# variable "security_rules" {
#   type = map(object({
#     priority                   = number
#     protocol                   = string
#     access                     = string
#     direction                  = string
#     source_port_range          = string
#     destination_port_range     = string
#     source_address_prefix      = string
#     destination_address_prefix = string
#   }))
# }