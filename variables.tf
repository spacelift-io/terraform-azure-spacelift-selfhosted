variable "location" {
  type        = string
  description = "The location in which the resources will be created"
}

variable "resource_group_name" {
  type        = string
  description = "The resource group name that will used for the created resources"
}

variable "app_domain" {
  type        = string
  description = "The domain under which the Spacelift instance will be hosted"
}

variable "k8s_namespace" {
  type        = string
  default     = "spacelift"
  description = "The namespace in which the Spacelift backend service will be deployed"
}

variable "db_sku_name" {
  type        = string
  description = "The SKU name of the postgres flexible server, in the tier_size form. Example values include 'GP_Standard_D2ads_v5', 'B_Standard_B2als_v2'."
}

variable "postgres_version" {
  type        = string
  description = "PostgreSQL major version for the flexible server. Example values include '16', '17', '18'."
}

variable "k8s_default_node_pool" {
  type = object({
    name                        = optional(string, "default")
    temporary_name_for_rotation = optional(string)
    min_count                   = optional(number, 1)
    max_count                   = optional(number, 3)
    max_pods                    = optional(number)
    vm_size                     = string
    auto_scaling_enabled        = optional(bool, false)
    upgrade_settings_max_surge  = optional(string, "10")
  })
  description = <<-EOT
  {
      name : "The name of the default k8s node pool"
      temporary_name_for_rotation : "Specifies the name of the temporary node pool used to cycle the default node pool for VM resizing"
      min_count : "The minimum number of nodes which should exist in this Node Pool"
      max_count : "The maximum number of nodes which should exist in this Node Pool"
      max_pods: "The maximum number of pods that can run on each node"
      vm_size : "The size of the Virtual Machine, for example 'Standard_D2as_v5'. Required."
      upgrade_settings_max_surge : "The maximum number or percentage of nodes which will be added to the Node Pool size during an upgrade"
  }
  EOT
}

variable "k8s_oidc_issuer_enabled" {
  type        = bool
  default     = false
  description = "Whether to enable the OIDC issuer on the AKS cluster. Azure does not allow disabling it again once it is enabled, so set this to true if your cluster already has it on."
}

variable "k8s_automatic_upgrade_channel" {
  type        = string
  default     = null
  description = "The automatic upgrade channel of the AKS cluster: 'patch', 'rapid', 'node-image' or 'stable'. Leave it null to keep automatic upgrades off."
}

variable "k8s_maintenance_window_auto_upgrade" {
  type = object({
    frequency    = string
    interval     = number
    duration     = number
    day_of_week  = optional(string)
    day_of_month = optional(number)
    week_index   = optional(string)
    start_time   = optional(string)
    utc_offset   = optional(string)
  })
  default     = null
  description = <<-EOT
  The maintenance window for automatic upgrades of the AKS cluster. Leave it null to let Azure pick the time.
  {
      frequency : "How often the window recurs: 'Daily', 'Weekly', 'AbsoluteMonthly' or 'RelativeMonthly'"
      interval : "The interval between windows, in units of the frequency"
      duration : "The length of the window in hours"
      day_of_week : "The day of the week for Weekly and RelativeMonthly windows"
      day_of_month : "The day of the month for AbsoluteMonthly windows"
      week_index : "The week of the month for RelativeMonthly windows: 'First', 'Second', 'Third', 'Fourth' or 'Last'"
      start_time : "The time the window starts at, in HH:mm format"
      utc_offset : "The UTC offset of start_time, for example '+00:00'"
  }
  EOT
}

variable "license_token" {
  type        = string
  description = "The JWT token for using Spacelift. Only required for generating the kubernetes_secrets output. It can be ignored if you are not using that output."
  default     = ""
  sensitive   = true
}

variable "encryption_rsa_private_key" {
  type        = string
  description = "The RSA private key of the Spacelift instance. Only required for generating the kubernetes_secrets output. It can be ignored if you are not using that output."
  default     = ""
  sensitive   = true
}

variable "spacelift_public_api" {
  type        = string
  description = "The public API to use when sending usage data. Only required for generating the kubernetes_secrets output. It can be ignored if you are not using that output."
  default     = ""
}

variable "spacelift_version" {
  type        = string
  description = "The version of Spacelift being installed. Only required for generating the kubernetes_secrets output. It can be ignored if you are not using that output."
  default     = ""
}

variable "drain_concurrency_async_jobs" {
  type        = number
  description = "Number of concurrent receivers for the async-jobs queue per drain pod."
  default     = 1
}

variable "drain_concurrency_async_jobs_fifo" {
  type        = number
  description = "Number of concurrent receivers for the async-jobs.fifo queue per drain pod."
  default     = 1
}

variable "drain_concurrency_cronjobs" {
  type        = number
  description = "Number of concurrent receivers for the cronjobs queue per drain pod."
  default     = 1
}

variable "drain_concurrency_dlq" {
  type        = number
  description = "Number of concurrent receivers for the DLQ queue per drain pod."
  default     = 1
}

variable "drain_concurrency_dlq_fifo" {
  type        = number
  description = "Number of concurrent receivers for the DLQ FIFO queue per drain pod."
  default     = 1
}

variable "drain_concurrency_events" {
  type        = number
  description = "Number of concurrent receivers for the events-inbox queue per drain pod."
  default     = 1
}

variable "drain_concurrency_iot" {
  type        = number
  description = "Number of concurrent receivers for the IoT queue per drain pod."
  default     = 1
}

variable "drain_concurrency_webhooks" {
  type        = number
  description = "Number of concurrent receivers for the webhooks queue per drain pod."
  default     = 1
}

variable "admin_username" {
  type        = string
  description = "The username for the Spacelift admin account. Only required for generating the kubernetes_secrets output. It can be ignored if you are not using that output."
  default     = ""
}

variable "admin_password" {
  type        = string
  description = "The password for the Spacelift admin account. Only required for generating the kubernetes_secrets output. It can be ignored if you are not using that output."
  default     = ""
  sensitive   = true
}

variable "vcs_gateway_domain" {
  type        = string
  description = "Domain for the VCS Gateway endpoint (e.g., vcs-gateway.spacelift.mycompany.com). Leave empty to disable VCS Gateway."
  default     = ""
}

variable "create_container_registry" {
  type        = bool
  default     = true
  description = <<-EOT
  Whether to create the Azure Container Registries for the Spacelift images: a private one for the backend image
  (with AcrPull for the AKS nodes) and a public one with anonymous pull for the launcher image.
  Set it to false to pull the images from an external registry, such as oci.spacelift.io. The image and registry
  name lines are then left out of the shell, kubernetes_secrets and helm_values outputs. To pull the images from
  oci.spacelift.io, set spacelift_registry_pull_secret_name as well. Kubernetes worker pools can no longer pull the
  launcher image anonymously either and need a pull secret for the registry you use.
  On an existing installation, setting it to false removes the registries from the module, see the README for how to
  keep or delete them.
  EOT
}

variable "spacelift_registry_pull_secret_name" {
  type        = string
  description = "Name of the Kubernetes secret holding your credentials for oci.spacelift.io. Set this to pull both the backend and launcher images from the Spacelift registry: the helm_values output then references this secret and enables the chart's launcher image, and no longer sets an image from the module's container registry. You create the secret yourself, in the namespace you install Spacelift to. Launcher pull credentials for worker pools are not covered by this secret, set them on the worker pool controller as well."
  default     = null

  validation {
    condition     = var.spacelift_registry_pull_secret_name != ""
    error_message = "spacelift_registry_pull_secret_name must not be empty."
  }
}
