output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "aks_cluster_name" {
  value = azurerm_kubernetes_cluster.aks.name
}

output "log_analytics_workspace_id" {
  value = azurerm_log_analytics_workspace.logs.id
}
