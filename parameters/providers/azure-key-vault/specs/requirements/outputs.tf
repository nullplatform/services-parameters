output "service_principal_object_id" {
  description = "Object (principal) ID of the existing service principal the Key Vault role was assigned to. Empty when service_principal.enable=false."
  value       = length(data.azuread_service_principal.this) > 0 ? data.azuread_service_principal.this[0].object_id : ""
}

output "workload_identity_client_id" {
  description = "Client ID of the managed identity created for AKS Workload Identity. Wire into the agent module as azure_client_id with azure_workload_identity = true. Empty when workload_identity.enable=false."
  value       = length(module.workload_identity) > 0 ? module.workload_identity[0].client_id : ""
}

output "workload_identity_principal_id" {
  description = "Principal (object) ID of the managed identity the Key Vault role was assigned to. Empty when workload_identity.enable=false."
  value       = length(module.workload_identity) > 0 ? module.workload_identity[0].principal_id : ""
}

output "tenant_id" {
  description = "Tenant ID tofu authenticates against. Wire into the agent as AZURE_TENANT_ID."
  value       = data.azurerm_client_config.current.tenant_id
}

output "vault_id" {
  description = "Resource ID of the Key Vault created by this module (the RBAC scope target). Empty when key_vault.enable=false."
  value       = length(azurerm_key_vault.this) > 0 ? azurerm_key_vault.this[0].id : ""
}

output "vault_uri" {
  description = "URI of the Key Vault created by this module. Empty when key_vault.enable=false."
  value       = length(azurerm_key_vault.this) > 0 ? azurerm_key_vault.this[0].vault_uri : ""
}
