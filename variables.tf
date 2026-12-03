variable "data_share_dataset_blob_storages" {
  description = <<EOT
Map of data_share_dataset_blob_storages, attributes below
Required:
    - container_name
    - data_share_id
    - name
    - storage_account (block):
        - name (required)
        - resource_group_name (required)
        - subscription_id (required)
Optional:
    - file_path
    - folder_path
EOT

  type = map(object({
    container_name = string
    data_share_id  = string
    name           = string
    file_path      = optional(string)
    folder_path    = optional(string)
    storage_account = object({
      name                = string
      resource_group_name = string
      subscription_id     = string
    })
  }))
  validation {
    condition = alltrue([
      for k, v in var.data_share_dataset_blob_storages : (
        can(regex("^[\\w-]{2,90}$", v.name))
      )
    ])
    error_message = "Dataset name can only contain number, letters, - and _, and must be between 2 and 90 characters long."
  }
  validation {
    condition = alltrue([
      for k, v in var.data_share_dataset_blob_storages : (
        (can(regex("^\\$root$|^\\$web$|^[0-9a-z-]+$", v.container_name))) && (length(v.container_name) >= 3 && length(v.container_name) <= 63) && (!can(regex("^-", v.container_name)))
      )
    ])
    error_message = "all of: only lowercase alphanumeric characters and hyphens allowed; must be between 3 and 63 characters; cannot begin with a hyphen"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_share_dataset_blob_storages : (
        can(regex("\\A([a-z0-9]{3,24})\\z", v.storage_account.name))
      )
    ])
    error_message = "can only consist of lowercase letters and numbers, and must be between 3 and 24 characters long"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_share_dataset_blob_storages : (
        length(v.storage_account.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_share_dataset_blob_storages : (
        !endswith(v.storage_account.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_share_dataset_blob_storages : (
        length(v.storage_account.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_share_dataset_blob_storages : (
        can(regex("^[-\\w._()]+$", v.storage_account.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_share_dataset_blob_storages : (
        can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.storage_account.subscription_id))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_share_dataset_blob_storages : (
        v.file_path == null || (length(v.file_path) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_share_dataset_blob_storages : (
        v.folder_path == null || (length(v.folder_path) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

