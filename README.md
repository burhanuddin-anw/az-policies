# Azure Policy as Code - RM1 Management Group

This Terraform implementation enforces comprehensive governance across all subscriptions under the RM1 Management Group.

## Overview

The solution implements Azure Policy as Code using Terraform to enforce governance requirements including:

1. **Allowed Locations** - Restricts resource deployment to UAE North region only
2. **Allowed Resource Types** - Whitelists specific Azure resource types
3. **Naming Convention** - Enforces prefixes like rg-rm1-*, vnet-rm1-*, aks-rm1-*
4. **Required Tags** - Mandates Environment, Owner, CostCenter, Project tags
5. **Tag Inheritance** - Inherits tags from resource group using Modify effect

## Architecture

```
az-policies/
├── main.tf                           # Main configuration
├── variables.tf                      # Input variables
├── outputs.tf                        # Output values
├── README.md                         # This file
└── modules/
    └── policy-definitions/
        ├── main.tf                   # Policy definitions
        ├── variables.tf              # Module variables
        └── outputs.tf                # Module outputs
```

## Policies Implemented

### 1. RM1 - Allowed Locations
- **Effect**: Deny
- **Scope**: All resources
- **Rule**: Resources can only be deployed in UAE North region

### 2. RM1 - Allowed Resource Types
- **Effect**: Deny
- **Scope**: All resources
- **Rule**: Only whitelisted resource types can be deployed

### 3. RM1 - Naming Convention
- **Effect**: Deny
- **Scope**: All resources
- **Rule**: Resources must follow naming patterns:
  - Resource Groups: `rg-rm1-*`
  - Virtual Networks: `vnet-rm1-*`
  - AKS Clusters: `aks-rm1-*`

### 4. RM1 - Required Tags
- **Effect**: Deny
- **Scope**: All resources
- **Rule**: Resources must have these tags:
  - Environment
  - Owner
  - CostCenter
  - Project

### 5. RM1 - Tag Inheritance
- **Effect**: Modify
- **Scope**: All resources (except resource groups)
- **Rule**: Inherits tags from parent resource group

## Usage

### Prerequisites

1. Terraform >= 1.0
2. Azure CLI >= 2.0
3. Appropriate Azure permissions on RM1 Management Group

### Deployment

1. **Initialize Terraform**
   ```bash
   terraform init
   ```

2. **Plan the deployment**
   ```bash
   terraform plan
   ```

3. **Apply the changes**
   ```bash
   terraform apply
   ```

### Variables

You can customize the deployment using these variables:

- `management_group_name`: Management group name (default: "RM1")
- `allowed_locations`: List of allowed regions (default: ["uaenorth"])
- `allowed_resource_types`: List of allowed resource types
- `required_tags`: List of required tags (default: ["Environment", "Owner", "CostCenter", "Project"])
- `naming_prefixes`: List of allowed naming prefixes

Example:
```bash
terraform apply -var="allowed_locations=[\"uaenorth\", \"uaecentral\"]"
```

### Outputs

The deployment provides these outputs:

- `management_group_id`: ID of the management group
- `policy_set_definition_id`: ID of the governance initiative
- `policy_assignment_id`: ID of the policy assignment
- `policy_definition_ids`: Map of all policy definition IDs

## Customization

### Adding New Resource Types

To add new resource types to the allowed list, modify the `allowed_resource_types` variable in `variables.tf` or pass it during deployment:

```bash
terraform apply -var="allowed_resource_types=[\"Microsoft.Storage/storageAccounts\", \"Microsoft.Network/virtualNetworks\", \"Microsoft.Compute/virtualMachines\", \"Microsoft.ContainerService/managedClusters\"]"
```

### Modifying Naming Conventions

To change naming conventions, update the policy rule in `modules/policy-definitions/main.tf` under the `naming_convention` resource.

### Adding New Required Tags

To add new required tags, modify the `required_tags` variable and update the tag inheritance policy accordingly.

## Monitoring

After deployment, you can monitor policy compliance through:

1. **Azure Portal**: Navigate to Policy → Compliance
2. **Azure CLI**: 
   ```bash
   az policy state list --management-group RM1
   ```
3. **PowerShell**:
   ```powershell
   Get-AzPolicyState -ManagementGroupName "RM1"
   ```

## Troubleshooting

### Common Issues

1. **Permission Errors**: Ensure you have Owner or User Access Administrator permissions on the management group
2. **Policy Conflicts**: Check for existing policies that might conflict
3. **Resource Type Issues**: Verify resource type names are exactly as expected by Azure

### Validation

To validate the deployment:

```bash
terraform validate
terraform fmt -check
```

## Security Considerations

1. **Least Privilege**: Use service principals with minimal required permissions
2. **State Management**: Store Terraform state securely (Azure Storage with encryption)
3. **Audit Trail**: Enable Azure Policy diagnostic logs for compliance auditing

## Support

For issues or questions:

1. Check Azure Policy documentation
2. Review Terraform Azure provider documentation
3. Validate policy rules using Azure Policy test tool
testing
## Version History

test
- **v1.0**: Initial implementation with all 5 governance policies
