variable "environment" {
  type        = string
  description = "Deployment environment (dev, uat, preprod, prod)."
  default     = "prod"
}

variable "location" {
  type        = string
  description = "Azure region for AKS and supporting infrastructure."
  default     = "eastus2"
}

variable "resource_group_name" {
  type        = string
  description = "Target Resource Group name for AKS platform."
  default     = "rg-aks-enterprise-prod"
}

variable "aks_cluster_name" {
  type        = string
  description = "Name of the Azure Kubernetes Service cluster."
  default     = "aks-enterprise-prod-01"
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes control plane version."
  default     = "1.30.3"
}

variable "acr_name" {
  type        = string
  description = "Globally unique name of the Azure Container Registry (alphanumeric)."
  default     = "acrenterpriseprod001"
}

variable "system_node_vm_size" {
  type        = string
  description = "VM SKU for the critical system node pool."
  default     = "Standard_D4s_v5"
}

variable "user_node_vm_size" {
  type        = string
  description = "VM SKU for the general workload user node pool."
  default     = "Standard_D8s_v5"
}

variable "aks_admin_group_object_ids" {
  type        = list(string)
  description = "Entra ID (Azure AD) Group Object IDs granted AKS Cluster Admin."
  default     = []
}

variable "tags" {
  type        = map(string)
  description = "Standard enterprise FinOps and governance tags."
  default = {
    Platform    = "AKS-Enterprise"
    ManagedBy   = "Terraform"
    Owner       = "Platform-Engineering"
    CostCenter  = "CC-4100"
  }
}
