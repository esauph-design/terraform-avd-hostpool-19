# Terraform AVD RBAC — Module 22

Terraform module for configuring user access to an existing Azure Virtual Desktop environment using Microsoft Entra ID security groups and Azure RBAC.

This module grants an existing Entra ID security group access to the AVD Desktop Application Group and permission to sign in to the Microsoft Entra-joined session hosts.

## Objective

Configure end-user authorization for the Azure Virtual Desktop environment created in the previous modules.

The module provides two authorization layers:

1. Desktop Virtualization User
   - Allows users to access the AVD Desktop Application Group.

2. Virtual Machine User Login
   - Allows users to authenticate to Microsoft Entra-joined Azure VMs.

The Entra ID security group already exists and is referenced using a Terraform data source rather than being created by this module.

## Architecture

```text
Microsoft Entra ID
       │
       ▼
AVDUsers2026
       │
       ├─────────────────────────────┐
       │                             │
       ▼                             ▼
Desktop Virtualization User   Virtual Machine User Login
       │                             │
       ▼                             ▼
dag-avd-prod                    rg-avd-prod
       │                             │
       ▼                             ▼
ws-avd-prod                  Session Hosts
       │                       │       │
       ▼                       ▼       ▼
SessionDesktop            avd-sh-01 avd-sh-02
                                   │
                                   ▼
                              Windows App
```

## Dependencies

This module depends on infrastructure created by previous Terraform projects.

### Module 19 — AVD Control Plane

Provides:

- AVD Host Pool
- Desktop Application Group
- Workspace
- Workspace/Application Group association

Remote state:

`terraform-avd-hostpool-19.tfstate`

The Application Group ID is consumed using Terraform remote state.

### Module 20 — Session Host Compute

Provides:

- avd-sh-01
- avd-sh-02
- Microsoft Entra-joined Windows 11 session hosts
- System-assigned managed identities
- AADLoginForWindows VM extensions

### Module 21 — AVD Registration

Registers the session hosts with:

`hp-avd-prod`

Both hosts were verified as:

- Status: Available
- AllowNewSession: True

## Existing Entra ID Group

The existing security group used for AVD access is:

`AVDUsers2026`

Terraform looks up the group rather than creating it:

```hcl
data "azuread_group" "avd_users" {
  display_name = var.avd_users_group_name
}
```

This maintains a clean ownership boundary.

The identity system owns the security group.

Module 22 owns the AVD authorization assigned to that group.

## Variables

The group name is configurable:

```hcl
variable "avd_users_group_name" {
  description = "Existing Entra ID security group authorized to access AVD"
  type        = string
}
```

Example:

```hcl
avd_users_group_name = "AVDUsers2026"
```

## AVD Desktop Access

The first role assignment grants the existing group access to the AVD Desktop Application Group:

```hcl
resource "azurerm_role_assignment" "avd_users" {
  scope                = data.terraform_remote_state.avd.outputs.application_group_id
  role_definition_name = "Desktop Virtualization User"
  principal_id         = data.azuread_group.avd_users.object_id
}
```

Authorization model:

```text
WHO
AVDUsers2026

WHAT
Desktop Virtualization User

WHERE
dag-avd-prod
```

This allows members of `AVDUsers2026` to discover and access the published AVD desktop.

## VM Login Authorization

AVD resource access and Windows VM login authorization are separate.

The group also requires:

`Virtual Machine User Login`

This role is assigned at the AVD resource group scope:

```hcl
resource "azurerm_role_assignment" "vm_user_login" {
  scope                = data.terraform_remote_state.avd.outputs.resource_group_id
  role_definition_name = "Virtual Machine User Login"
  principal_id         = data.azuread_group.avd_users.object_id
}
```

This allows members of `AVDUsers2026` to authenticate to the Microsoft Entra-joined session host VMs.

Resource group scope was selected because `rg-avd-prod` is dedicated to the AVD environment.

In environments where a resource group contains unrelated VMs, VM-level scope may be more appropriate.

## Microsoft Entra Authentication

The session hosts use Microsoft Entra ID rather than Active Directory domain join.

The session host configuration was verified with:

```powershell
dsregcmd /status
```

Example result:

```text
AzureAdJoined    : YES
EnterpriseJoined : NO
DomainJoined     : NO
DeviceAuthStatus : SUCCESS
```

The host pool was also configured to use Microsoft Entra authentication for RDP:

```hcl
custom_rdp_properties = "enablerdsaadauth:i:1;"
```

This property is maintained by Module 19 because it belongs to the AVD Host Pool configuration.

## Outputs

The module exports:

```hcl
output "avd_users_group_name" {
  description = "Entra ID group granted access to Azure Virtual Desktop"
  value       = data.azuread_group.avd_users.display_name
}

output "avd_users_group_object_id" {
  description = "Object ID of the Entra ID group granted AVD access"
  value       = data.azuread_group.avd_users.object_id
}

output "role_assignment_id" {
  description = "ID of the Desktop Virtualization User role assignment"
  value       = azurerm_role_assignment.avd_users.id
}

output "application_group_id" {
  description = "AVD Desktop Application Group receiving the RBAC assignment"
  value       = data.terraform_remote_state.avd.outputs.application_group_id
}
```

## Deployment

Initialize Terraform:

```powershell
terraform init
```

Format:

```powershell
terraform fmt
```

Validate:

```powershell
terraform validate
```

Review:

```powershell
terraform plan
```

Deploy:

```powershell
terraform apply
```

Final verification:

```powershell
terraform plan
```

Expected result:

```text
No changes. Your infrastructure matches the configuration.
```

## Troubleshooting

### Existing Entra Group Not Found

The initial configuration referenced:

`AVD-Users-Prod`

Terraform returned:

```text
Error: No group found matching specified filter
(displayName eq 'AVD-Users-Prod')
```

The group name had originally been used as an example and did not exist in the tenant.

Existing groups were enumerated using Azure CLI:

```powershell
az ad group list `
  --query "[].{DisplayName:displayName, ObjectId:id}" `
  --output table
```

An existing group was identified:

`AVDUsers2026`

`terraform.tfvars` was updated to use the existing group.

Terraform then successfully resolved the group using the `azuread_group` data source.

### Get-AzADGroup Not Available

An attempt to enumerate Entra groups with:

```powershell
Get-AzADGroup
```

failed because the required Az PowerShell module was not available in the current PowerShell environment.

Azure CLI was used instead:

```powershell
az ad group list
```

This avoided installing an additional PowerShell module solely for group discovery.

### User Could See Desktop but Could Not Log In

After assigning:

`Desktop Virtualization User`

the user successfully discovered:

- Production AVD Workspace
- SessionDesktop

However, launching the desktop resulted in:

```text
Your credentials did not work
The logon attempt failed
```

The password was known to be valid.

This confirmed that AVD resource entitlement was functioning but Windows session authentication was failing.

### Verify Session Host Managed Identity

The VM was checked using:

```powershell
az vm show `
  --resource-group rg-avd-prod `
  --name avd-sh-01 `
  --query "{Identity:identity,SecurityProfile:securityProfile}" `
  --output json
```

The VM had:

```text
type: SystemAssigned
```

confirming that the required system-assigned managed identity was present.

### Verify Microsoft Entra Join

Inside the session host:

```powershell
dsregcmd /status
```

returned:

```text
AzureAdJoined    : YES
EnterpriseJoined : NO
DomainJoined     : NO
DeviceAuthStatus : SUCCESS
```

This confirmed that the session host was correctly Microsoft Entra joined.

### Add VM Login RBAC

The AVD security group initially had only:

`Desktop Virtualization User`

This controls access to the AVD Desktop Application Group but doesn't provide the separate Azure VM login authorization.

The following role was added:

`Virtual Machine User Login`

The resulting authorization architecture became:

```text
AVDUsers2026
│
├── Desktop Virtualization User
│      └── dag-avd-prod
│
└── Virtual Machine User Login
       └── rg-avd-prod
```

### Verify Host Pool RDP Properties

The host pool was checked using:

```powershell
Get-AzWvdHostPool `
  -ResourceGroupName "rg-avd-prod" `
  -Name "hp-avd-prod" |
Select-Object Name, CustomRdpProperty
```

`CustomRdpProperty` was empty.

Module 19 was therefore updated with:

```hcl
custom_rdp_properties = "enablerdsaadauth:i:1;"
```

Terraform modified the existing host pool without replacing it.

### Login Still Failed After Configuration Change

Logging out and back into Windows App did not immediately resolve the authentication failure.

The session host VMs were then restarted.

After the restart, the same user successfully connected through Windows App to the AVD desktop.

Final result:

```text
Windows App
    ↓
Production AVD Workspace
    ↓
SessionDesktop
    ↓
Microsoft Entra Authentication
    ↓
AVD Session Host
    ↓
Windows 11 Desktop

SUCCESS
```

The password reset was not the resolution.

The successful connection occurred after the required RBAC and RDP authentication configuration was present and the session hosts were restarted.

## Functional Validation

The module was validated at multiple layers:

### Terraform

```text
No changes. Your infrastructure matches the configuration.
```

### AVD Resource Access

The authorized user could see:

`Production AVD Workspace`

and:

`SessionDesktop`

### Session Host

The VM reported:

```text
AzureAdJoined    : YES
DeviceAuthStatus : SUCCESS
```

### End User

The user successfully launched `SessionDesktop` using Windows App and established an interactive Windows 11 AVD session.

## Key Lessons

- Existing identity objects should normally be consumed with Terraform data sources when another system owns them.
- `Desktop Virtualization User` controls access to AVD resources.
- `Virtual Machine User Login` controls login authorization to Microsoft Entra-joined Azure VMs.
- A user being able to see an AVD desktop doesn't prove they can authenticate to the session host.
- A successful Terraform deployment doesn't replace end-to-end user testing.
- Microsoft Entra join state can be verified with `dsregcmd /status`.
- Host pool RDP authentication properties are separate from RBAC.
- Configuration changes affecting the authentication path may require session host restart before troubleshooting further.
- Terraform remote state allows Module 22 to consume Module 19 resources without taking ownership of them.
- Final `terraform plan` with no changes verifies Terraform idempotency and state alignment.