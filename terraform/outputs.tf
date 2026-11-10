output "resource_group_name" {
  description = "Azure Resource Group containing the observability lab."
  value       = module.azure_infra.resource_group_name
}

output "aks_cluster_name" {
  description = "AKS cluster name for kubectl configuration."
  value       = module.azure_infra.aks_cluster_name
}

output "log_analytics_workspace_id" {
  description = "Azure Log Analytics Workspace ID."
  value       = module.azure_infra.log_analytics_workspace_id
}

output "dynatrace_alerting_profile_id" {
  description = "Dynatrace Alerting Profile ID."
  value       = module.dynatrace.alerting_profile_id
}

output "dynatrace_dashboard_id" {
  description = "Dynatrace Golden Signals Dashboard ID."
  value       = module.dynatrace.dashboard_id
}
