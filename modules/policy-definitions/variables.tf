variable "management_group_id" {
  description = "The ID of the management group where policies will be created"
  type        = string
  
  validation {
    condition     = can(regex("^/providers/Microsoft.Management/managementGroups/", var.management_group_id))
    error_message = "The management_group_id must be a valid Azure management group ID starting with '/providers/Microsoft.Management/managementGroups/'."
  }
}
