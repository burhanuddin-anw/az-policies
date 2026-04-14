terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# Get current management group
data "azurerm_management_group" "rm1" {
  name = "RM1"
}

# Call the policy definitions module
module "policy_definitions" {
  source = "./modules/policy-definitions"
  management_group_id = data.azurerm_management_group.rm1.id
}

# Create the policy set definition (initiative)
resource "azurerm_management_group_policy_set_definition" "rm1_governance_initiative" {
  name                = "rm1-governance-initiative"
  display_name        = "RM1 Governance Initiative"
  description         = "Comprehensive governance policies for RM1 Management Group including location, resource types, naming conventions, and tagging requirements"
  management_group_id = data.azurerm_management_group.rm1.id
  policy_type         = "Custom"
  
  policy_definition_reference {
    policy_definition_id = module.policy_definitions.allowed_locations_policy_id
    parameter_values = jsonencode({
      allowedLocations = {
        value = "[parameters('allowedLocations')]"
      }
    })
  }
  
  policy_definition_reference {
    policy_definition_id = module.policy_definitions.naming_convention_policy_id
  }
  
  policy_definition_reference {
    policy_definition_id = module.policy_definitions.allowed_resource_types_policy_id
    parameter_values = jsonencode({
      allowedResourceTypes = {
        value = "[parameters('allowedResourceTypes')]"
      }
    })
  }
  
  policy_definition_reference {
    policy_definition_id = module.policy_definitions.required_tags_policy_id
    parameter_values = jsonencode({
      requiredTags = {
        value = "[parameters('requiredTags')]"
      }
    })
  }
  
  policy_definition_reference {
    policy_definition_id = module.policy_definitions.tag_inheritance_policy_id
  }
  
  parameters = jsonencode({
    allowedLocations = {
      type = "Array"
      metadata = {
        displayName = "Allowed locations"
        description = "The list of locations that resources can be deployed to"
      }
      value = ["uaenorth"]
    }
    
    allowedResourceTypes = {
      type = "Array"
      metadata = {
        displayName = "Allowed resource types"
        description = "The list of resource types that can be deployed"
      }
      value = [
        "Microsoft.Storage/storageAccounts",
        "Microsoft.Network/virtualNetworks",
        "Microsoft.Network/networkSecurityGroups",
        "Microsoft.Compute/virtualMachines",
        "Microsoft.ContainerService/managedClusters",
        "Microsoft.Sql/servers",
        "Microsoft.Sql/servers/databases",
        "Microsoft.KeyVault/vaults",
        "Microsoft.ApplicationInsights/components",
        "Microsoft.Insights/components",
        "Microsoft.OperationalInsights/workspaces",
        "Microsoft.Web/serverFarms",
        "Microsoft.Web/sites",
        "Microsoft.Network/publicIPAddresses",
        "Microsoft.Network/loadBalancers",
        "Microsoft.Network/applicationGateways",
        "Microsoft.Compute/availabilitySets",
        "Microsoft.Compute/disks"
      ]
    }
    
    requiredTags = {
      type = "Array"
      metadata = {
        displayName = "Required tags"
        description = "The list of required tags for resources"
      }
      value = ["Environment", "Owner", "CostCenter", "Project"]
    }
  })
}

# Assign the initiative to the management group
resource "azurerm_management_group_policy_assignment" "rm1_governance_assignment" {
  name                 = "rm1-gov-assign"
  display_name         = "RM1 Governance Policy Assignment"
  description          = "Assign RM1 governance initiative to all subscriptions under RM1 Management Group"
  management_group_id  = data.azurerm_management_group.rm1.id
  policy_definition_id = azurerm_management_group_policy_set_definition.rm1_governance_initiative.id
  location             = "uaenorth"
  
  identity {
    type = "SystemAssigned"
  }
  
  parameters = jsonencode({
    allowedLocations = {
      type = "Array"
      metadata = {
        displayName = "Allowed locations"
        description = "The list of locations that resources can be deployed to"
      }
      value = ["uaenorth"]
    }
    
    allowedResourceTypes = {
      type = "Array"
      metadata = {
        displayName = "Allowed resource types"
        description = "The list of resource types that can be deployed"
      }
      value = [
        "Microsoft.Storage/storageAccounts",
        "Microsoft.Network/virtualNetworks",
        "Microsoft.Network/networkSecurityGroups",
        "Microsoft.Compute/virtualMachines",
        "Microsoft.ContainerService/managedClusters",
        "Microsoft.Sql/servers",
        "Microsoft.Sql/servers/databases",
        "Microsoft.KeyVault/vaults",
        "Microsoft.ApplicationInsights/components",
        "Microsoft.Insights/components",
        "Microsoft.OperationalInsights/workspaces",
        "Microsoft.Web/serverFarms",
        "Microsoft.Web/sites",
        "Microsoft.Network/publicIPAddresses",
        "Microsoft.Network/loadBalancers",
        "Microsoft.Network/applicationGateways",
        "Microsoft.Compute/availabilitySets",
        "Microsoft.Compute/disks"
      ]
    }
    
    requiredTags = {
      type = "Array"
      metadata = {
        displayName = "Required tags"
        description = "The list of required tags for resources"
      }
      value = ["Environment", "Owner", "CostCenter", "Project"]
    }
  })
}
