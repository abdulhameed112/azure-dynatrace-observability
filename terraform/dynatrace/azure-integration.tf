resource "dynatrace_azure_credentials" "azure_monitoring" {
  count = var.enable_azure_cloud_connector ? 1 : 0

  label                        = "${var.prefix}-${var.environment}-azure"
  active                       = true
  auto_tagging                 = true
  directory_id                 = var.azure_tenant_id
  app_id                       = var.azure_app_id
  key                          = var.azure_client_secret
  monitor_only_tagged_entities = false
}
