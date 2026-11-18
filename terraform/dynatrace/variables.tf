variable "prefix" {
  type = string
}

variable "environment" {
  type = string
}

variable "azure_tenant_id" {
  type = string
}

variable "azure_app_id" {
  type = string
}

variable "azure_client_secret" {
  type      = string
  sensitive = true
}

variable "alert_email" {
  type = string
}

variable "enable_azure_cloud_connector" {
  type    = bool
  default = true
}
