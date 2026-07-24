# Terraform Azure Virtual Desktop Host Pool - Module 19

This project deploys the logical components of an Azure Virtual Desktop (AVD) environment using Terraform.

## Resources Deployed

- Azure Resource Group
- Azure Virtual Desktop Host Pool
- Azure Virtual Desktop Application Group (Desktop)
- Azure Virtual Desktop Workspace
- Workspace and Application Group Association

## Azure Virtual Desktop Architecture

```
User
  ↓
Workspace
  ↓
Desktop Application Group
  ↓
Host Pool
  ↓
Session Hosts (Future Module)
  ↓
Azure Virtual Machines
```

> Note: This module deploys the Azure Virtual Desktop control plane only. Session Hosts and user assignments will be implemented in future modules.

## Features

- Pooled Host Pool deployment
- BreadthFirst load balancing
- Start VM on Connect enabled
- Workspace and Application Group association
- Production-style naming conventions
- Resource tagging support
- Terraform outputs for resource IDs

## Project Structure

```
terraform-avd-hostpool-19
│
├── main.tf
├── variables.tf
├── terraform.tfvars
├── outputs.tf
├── providers.tf
├── README.md
└── .gitignore
```

## Variables

| Variable | Description |
|---------|---------|
| resource_group_name | Resource Group name |
| location | Azure region |
| host_pool_name | Host Pool name |
| friendly_name | Host Pool friendly name |
| host_pool_type | Personal or Pooled |
| load_balancer_type | BreadthFirst or DepthFirst |
| start_vm_on_connect | Automatically start session hosts when users connect |
| validate_environment | Validate the AVD environment |
| application_group_name | Application Group name |
| application_group_type | Desktop or RemoteApp |
| application_group_friendly_name | Friendly name for the Application Group |
| application_group_description | Application Group description |
| workspace_name | Workspace name |
| workspace_friendly_name | Friendly name for the Workspace |
| workspace_description | Workspace description |

## Outputs

- host_pool_id
- application_group_id
- workspace_id

## Deployment

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

## Notes

This project is part of a Terraform and Azure Infrastructure learning path focused on building production-oriented Azure Virtual Desktop environments using Infrastructure as Code.