# Policy 1: Allowed Locations - UAE North only
resource "azurerm_policy_definition" "allowed_locations" {
  name                = "rm1-allowed-locations"
  display_name        = "RM1 - Allowed Locations"
  description         = "Restricts resource deployment to UAE North region only"
  management_group_id = var.management_group_id
  policy_type         = "Custom"
  mode                = "Indexed"
  
  policy_rule = jsonencode({
    if = {
      field = "location"
      notIn = "[parameters('allowedLocations')]"
    }
    then = {
      effect = "deny"
    }
  })
  
  parameters = jsonencode({
    allowedLocations = {
      type = "Array"
      metadata = {
        displayName = "Allowed locations"
        description = "The list of locations that resources can be deployed to"
        strongType = "location"
      }
    }
  })
}

# Policy 2: Allowed Resource Types
resource "azurerm_policy_definition" "allowed_resource_types" {
  name                = "rm1-allowed-resource-types"
  display_name        = "RM1 - Allowed Resource Types"
  description         = "Restricts deployment to specific allowed Azure resource types"
  management_group_id = var.management_group_id
  policy_type         = "Custom"
  mode                = "Indexed"
  
  policy_rule = jsonencode({
    if = {
      field = "type"
      notIn = "[parameters('allowedResourceTypes')]"
    }
    then = {
      effect = "deny"
    }
  })
  
  parameters = jsonencode({
    allowedResourceTypes = {
      type = "Array"
      metadata = {
        displayName = "Allowed resource types"
        description = "The list of resource types that can be deployed"
      }
    }
  })
}

# Policy 3: Naming Convention
resource "azurerm_policy_definition" "naming_convention" {
  name                = "rm1-naming-convention"
  display_name        = "RM1 - Naming Convention"
  description         = "Enforces naming conventions with rm1 prefix for resources"
  management_group_id = var.management_group_id
  policy_type         = "Custom"
  mode                = "Indexed"
  
  policy_rule = jsonencode({
    if = {
      anyOf = [
        {
          field = "name"
          notLike = "rg-rm1-*"
        },
        {
          field = "name"
          notLike = "vnet-rm1-*"
        },
        {
          field = "name"
          notLike = "aks-rm1-*"
        }
      ]
    }
    then = {
      effect = "deny"
    }
  })
}

# Policy 4: Required Tags
resource "azurerm_policy_definition" "required_tags" {
  name                = "rm1-required-tags"
  display_name        = "RM1 - Required Tags"
  description         = "Requires specific tags to be applied to all resources"
  management_group_id = var.management_group_id
  policy_type         = "Custom"
  mode                = "Indexed"
  
  policy_rule = jsonencode({
    if = {
      anyOf = [
        {
          field = "[concat('tags[', parameters('requiredTags')[0], ']')]"
          exists = "false"
        }
      ]
    }
    then = {
      effect = "deny"
    }
  })
  
  parameters = jsonencode({
    requiredTags = {
      type = "Array"
      defaultValue = [
        "Environment"
      ]
      metadata = {
        displayName = "Required tags"
        description = "The list of required tags for resources"
      }
    }
  })
}

# Policy 5: Tag Inheritance (Modify effect)
resource "azurerm_policy_definition" "tag_inheritance" {
  name                = "rm1-tag-inheritance"
  display_name        = "RM1 - Tag Inheritance"
  description         = "Inherits tags from resource group to resources using Modify effect"
  management_group_id = var.management_group_id
  policy_type         = "Custom"
  mode                = "Indexed"
  
  policy_rule = jsonencode({
    if = {
      field = "type"
      notEquals = "Microsoft.Resources/subscriptions/resourceGroups"
    }
    then = {
      effect = "modify"
      details = {
        roleDefinitionIds = [
          "/providers/microsoft.authorization/roleDefinitions/b24988ac-6180-42a0-ab88-20f7382dd24c"
        ]
        operations = [
          {
            operation = "add"
            field = "tags['Environment']"
            value = "[resourcegroup().tags['Environment']]"
          },
          {
            operation = "add"
            field = "tags['Owner']"
            value = "[resourcegroup().tags['Owner']]"
          },
          {
            operation = "add"
            field = "tags['CostCenter']"
            value = "[resourcegroup().tags['CostCenter']]"
          },
          {
            operation = "add"
            field = "tags['Project']"
            value = "[resourcegroup().tags['Project']]"
          }
        ]
      }
    }
  })
}
