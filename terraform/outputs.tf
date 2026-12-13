output "aks_cluster_name" {
  description = "Provisioned AKS cluster name."
  value       = azurerm_kubernetes_cluster.aks.name
}

output "aks_oidc_issuer_url" {
  description = "OIDC Issuer URL for Workload Identity federation."
  value       = azurerm_kubernetes_cluster.aks.oidc_issuer_url
}

output "acr_login_server" {
  description = "Azure Container Registry login server FQDN."
  value       = azurerm_container_registry.acr.login_server
}

output "kube_config_command" {
  description = "Azure CLI command to merge AKS credentials."
  value       = "az aks get-credentials --resource-group ${azurerm_resource_group.aks.name} --name ${azurerm_kubernetes_cluster.aks.name}"
}
