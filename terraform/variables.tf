variable "subscription_id" {
  description = "Azure Subscription ID."
  type        = string
}

variable "location" {
  description = "Azure region for deployment."
  type        = string
  default     = "eastus"
}

variable "prefix" {
  description = "Short naming prefix for Azure & Dynatrace resources."
  type        = string
  default     = "dt-obs"
}

variable "environment" {
  description = "Environment tag (dev, staging, prod)."
  type        = string
  default     = "prod"
}

variable "aks_node_count" {
  description = "Number of worker nodes in the default AKS node pool."
  type        = number
  default     = 1
}

variable "aks_vm_size" {
  description = "VM size for AKS worker nodes (cost-optimized default)."
  type        = string
  default     = "Standard_B2s"
}

variable "azure_tenant_id" {
  description = "Microsoft Entra ID (Azure AD) Tenant ID for Dynatrace Azure integration."
  type        = string
}

variable "azure_app_id" {
  description = "Service Principal Application (Client) ID used by Dynatrace to read Azure metrics."
  type        = string
}

variable "azure_client_secret" {
  description = "Service Principal client secret (pass via TF_VAR_azure_client_secret, never commit)."
  type        = string
  sensitive   = true
}

variable "alert_email" {
  description = "Email address for Dynatrace problem notifications."
  type        = string
}

variable "enable_dynatrace_azure_integration" {
  description = "Set true once your Dynatrace SaaS trial/tenant and Service Principal are ready."
  type        = bool
  default     = true
}
