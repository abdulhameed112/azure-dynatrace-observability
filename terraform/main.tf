locals {
  tags = {
    project     = "azure-dynatrace-observability"
    environment = var.environment
    managed_by  = "terraform"
  }
}

module "azure_infra" {
  source = "./azure-infra"

  prefix         = var.prefix
  location       = var.location
  aks_node_count = var.aks_node_count
  aks_vm_size    = var.aks_vm_size
  tags           = local.tags
}

module "dynatrace" {
  source = "./dynatrace"

  prefix                       = var.prefix
  environment                  = var.environment
  azure_tenant_id              = var.azure_tenant_id
  azure_app_id                 = var.azure_app_id
  azure_client_secret          = var.azure_client_secret
  alert_email                  = var.alert_email
  enable_azure_cloud_connector = var.enable_dynatrace_azure_integration
}
