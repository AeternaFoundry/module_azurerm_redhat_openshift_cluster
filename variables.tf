variable "redhat_openshift_clusters" {
  description = <<EOT
Map of redhat_openshift_clusters, attributes below
Required:
    - location
    - name
    - resource_group_name
    - api_server_profile (block):
        - visibility (required)
    - cluster_profile (block):
        - domain (required)
        - fips_enabled (optional)
        - managed_resource_group_name (optional)
        - pull_secret (optional)
        - version (required)
    - ingress_profile (block):
        - visibility (required)
    - main_profile (block):
        - disk_encryption_set_id (optional)
        - encryption_at_host_enabled (optional)
        - subnet_id (required)
        - vm_size (required)
    - network_profile (block):
        - load_balancer_profile (optional, block):
            - managed_outbound_ip_count (required)
        - outbound_type (optional)
        - pod_cidr (required)
        - preconfigured_network_security_group_enabled (optional)
        - service_cidr (required)
    - worker_profile (block):
        - disk_encryption_set_id (optional)
        - disk_size_gb (required)
        - encryption_at_host_enabled (optional)
        - node_count (required)
        - subnet_id (required)
        - vm_size (required)
Optional:
    - tags
    - identity (block):
        - identity_ids (required)
        - type (required)
    - platform_workload_identity_profile (block):
        - platform_workload_identity (required, block):
            - identity_id (required)
            - name (required)
        - upgradeable_to (optional)
    - service_principal (block):
        - client_id (required)
        - client_secret (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location            = string
    name                = string
    resource_group_name = string
    tags                = optional(map(string))
    api_server_profile = object({
      visibility = string
    })
    cluster_profile = object({
      domain                      = string
      fips_enabled                = optional(bool)
      managed_resource_group_name = optional(string)
      pull_secret                 = optional(string)
      version                     = string
    })
    ingress_profile = object({
      visibility = string
    })
    main_profile = object({
      disk_encryption_set_id     = optional(string)
      encryption_at_host_enabled = optional(bool)
      subnet_id                  = string
      vm_size                    = string
    })
    network_profile = object({
      load_balancer_profile = optional(object({
        managed_outbound_ip_count = number
      }))
      outbound_type                                = optional(string)
      pod_cidr                                     = string
      preconfigured_network_security_group_enabled = optional(bool)
      service_cidr                                 = string
    })
    worker_profile = object({
      disk_encryption_set_id     = optional(string)
      disk_size_gb               = number
      encryption_at_host_enabled = optional(bool)
      node_count                 = number
      subnet_id                  = string
      vm_size                    = string
    })
    identity = optional(object({
      identity_ids = set(string)
      type         = string
    }))
    platform_workload_identity_profile = optional(object({
      platform_workload_identity = list(object({
        identity_id = string
        name        = string
      }))
      upgradeable_to = optional(string)
    }))
    service_principal = optional(object({
      client_id     = string
      client_secret = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.platform_workload_identity_profile == null || (length(v.platform_workload_identity_profile.platform_workload_identity) >= 1)
      )
    ])
    error_message = "Each platform_workload_identity list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        contains(["Private", "Public"], v.api_server_profile.visibility)
      )
    ])
    error_message = "must be one of: \"Private\", \"Public\""
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        length(v.cluster_profile.domain) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        can(regex("^\\d+\\.\\d+\\.\\d+$", v.cluster_profile.version))
      )
    ])
    error_message = "[from validate.ClusterVersion: must match ^\\d+\\.\\d+\\.\\d+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.cluster_profile.managed_resource_group_name == null || ((length(v.cluster_profile.managed_resource_group_name) >= 0 && length(v.cluster_profile.managed_resource_group_name) <= 90) && (!can(regex("\\.$", v.cluster_profile.managed_resource_group_name))) && (can(regex("^[0-9a-z-._()]+$", v.cluster_profile.managed_resource_group_name))))
      )
    ])
    error_message = "all of: must be between 0 and 90 characters; may not end with a period; may only contain lowercase alpha characters, digit, dash, underscores, parentheses and periods"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.cluster_profile.pull_secret == null || (length(v.cluster_profile.pull_secret) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        contains(["Private", "Public"], v.ingress_profile.visibility)
      )
    ])
    error_message = "must be one of: \"Private\", \"Public\""
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        can(regex("^(/[^/]+/[^/]+)+$", v.main_profile.subnet_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        length(v.main_profile.vm_size) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.main_profile.disk_encryption_set_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.main_profile.disk_encryption_set_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}(/([0-9]|[1-2][0-9]|3[0-2]))?$", v.network_profile.pod_cidr))
      )
    ])
    error_message = "must start with IPV4 address and/or slash, number of bits (0-32) as prefix. Example: 127.0.0.1/8"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        can(regex("^([0-9]{1,3}\\.){3}[0-9]{1,3}(/([0-9]|[1-2][0-9]|3[0-2]))?$", v.network_profile.service_cidr))
      )
    ])
    error_message = "must start with IPV4 address and/or slash, number of bits (0-32) as prefix. Example: 127.0.0.1/8"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.network_profile.load_balancer_profile == null || (v.network_profile.load_balancer_profile.managed_outbound_ip_count >= 1 && v.network_profile.load_balancer_profile.managed_outbound_ip_count <= 20)
      )
    ])
    error_message = "must be between 1 and 20"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.network_profile.outbound_type == null || (contains(["Loadbalancer", "UserDefinedRouting"], v.network_profile.outbound_type))
      )
    ])
    error_message = "must be one of: \"Loadbalancer\", \"UserDefinedRouting\""
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.worker_profile.disk_size_gb >= 128
      )
    ])
    error_message = "must be at least 128"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.worker_profile.node_count >= 3 && v.worker_profile.node_count <= 60
      )
    ])
    error_message = "must be between 3 and 60"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        can(regex("^(/[^/]+/[^/]+)+$", v.worker_profile.subnet_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        length(v.worker_profile.vm_size) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.worker_profile.disk_encryption_set_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.worker_profile.disk_encryption_set_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.identity == null || (contains(["UserAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.identity == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.platform_workload_identity_profile == null || (alltrue([for item in v.platform_workload_identity_profile.platform_workload_identity : (can(regex("^(/[^/]+/[^/]+)+$", item.identity_id)))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.platform_workload_identity_profile == null || (alltrue([for item in v.platform_workload_identity_profile.platform_workload_identity : (length(item.name) > 0)]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.platform_workload_identity_profile == null || (v.platform_workload_identity_profile.upgradeable_to == null || (can(regex("^\\d+\\.\\d+\\.\\d+$", v.platform_workload_identity_profile.upgradeable_to))))
      )
    ])
    error_message = "[from validate.ClusterVersion: must match ^\\d+\\.\\d+\\.\\d+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.service_principal == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.service_principal.client_id)))
      )
    ])
    error_message = "must be a valid UUID"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.service_principal == null || (length(v.service_principal.client_secret) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.redhat_openshift_clusters : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

