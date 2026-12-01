mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id = "00000000-0000-0000-0000-000000000001"
    }
  }

  mock_resource "azurerm_key_vault" {
    defaults = {
      id        = "/subscriptions/sub/resourceGroups/acme-prod/providers/Microsoft.KeyVault/vaults/acme-kv"
      vault_uri = "https://acme-kv.vault.azure.net/"
    }
  }

  mock_resource "azurerm_user_assigned_identity" {
    defaults = {
      id           = "/subscriptions/sub/resourceGroups/acme-prod/providers/Microsoft.ManagedIdentity/userAssignedIdentities/acme-parameters"
      client_id    = "11111111-1111-1111-1111-111111111111"
      principal_id = "22222222-2222-2222-2222-222222222222"
    }
  }
}

mock_provider "azuread" {}

run "workload_identity_disabled_by_default" {
  command = apply

  assert {
    condition     = length(module.workload_identity) == 0
    error_message = "No managed identity should be created unless workload_identity.enable=true."
  }

  assert {
    condition     = output.workload_identity_client_id == ""
    error_message = "workload_identity_client_id should be empty when disabled."
  }
}

run "workload_identity_on_existing_and_created_vaults" {
  command = apply

  variables {
    key_vault = {
      enable              = true
      name                = "acme-kv"
      resource_group_name = "acme-prod"
      location            = "eastus"
    }
    workload_identity = {
      enable              = true
      name                = "acme-parameters"
      resource_group_name = "acme-prod"
      location            = "eastus"
      oidc_issuer_url     = "https://eastus.oic.prod-aks.azure.com/tenant/cluster/"
      key_vault_ids       = ["/subscriptions/sub/resourceGroups/acme-prod/providers/Microsoft.KeyVault/vaults/existing-kv"]
    }
  }

  assert {
    condition     = length(module.workload_identity) == 1
    error_message = "One managed identity should be created."
  }

  assert {
    condition     = toset(keys(local.workload_identity_role_assignments)) == toset(["key_vault_0", "created_key_vault"])
    error_message = "The identity should get a role on the existing vault and on the vault created here."
  }

  assert {
    condition     = local.workload_identity_role_assignments["key_vault_0"].scope == "/subscriptions/sub/resourceGroups/acme-prod/providers/Microsoft.KeyVault/vaults/existing-kv"
    error_message = "The existing vault's role assignment should be scoped to that vault."
  }

  assert {
    condition     = local.workload_identity_role_assignments["created_key_vault"].scope == azurerm_key_vault.this[0].id
    error_message = "The created vault's role assignment should be scoped to the created vault."
  }

  assert {
    condition     = alltrue([for assignment in values(local.workload_identity_role_assignments) : assignment.role_definition_name == "Key Vault Secrets Officer"])
    error_message = "Every role assignment should default to Key Vault Secrets Officer."
  }

  assert {
    condition     = output.workload_identity_client_id == "11111111-1111-1111-1111-111111111111"
    error_message = "workload_identity_client_id should be the managed identity's client id."
  }

  assert {
    condition     = output.workload_identity_principal_id == "22222222-2222-2222-2222-222222222222"
    error_message = "workload_identity_principal_id should be the managed identity's principal id."
  }

  assert {
    condition     = length(local.vault_ids) == 0
    error_message = "The service principal grant should stay disabled."
  }
}

run "workload_identity_needs_a_vault" {
  command = plan

  variables {
    workload_identity = {
      enable              = true
      name                = "acme-parameters"
      resource_group_name = "acme-prod"
      location            = "eastus"
      oidc_issuer_url     = "https://eastus.oic.prod-aks.azure.com/tenant/cluster/"
    }
  }

  expect_failures = [terraform_data.validation]
}

run "workload_identity_needs_the_oidc_issuer" {
  command = plan

  variables {
    workload_identity = {
      enable              = true
      name                = "acme-parameters"
      resource_group_name = "acme-prod"
      location            = "eastus"
      key_vault_ids       = ["/subscriptions/sub/resourceGroups/acme-prod/providers/Microsoft.KeyVault/vaults/existing-kv"]
    }
  }

  expect_failures = [var.workload_identity]
}

run "workload_identity_rejects_management_roles" {
  command = plan

  variables {
    workload_identity = {
      enable              = true
      name                = "acme-parameters"
      resource_group_name = "acme-prod"
      location            = "eastus"
      oidc_issuer_url     = "https://eastus.oic.prod-aks.azure.com/tenant/cluster/"
      key_vault_ids       = ["/subscriptions/sub/resourceGroups/acme-prod/providers/Microsoft.KeyVault/vaults/existing-kv"]
      role                = "Owner"
    }
  }

  expect_failures = [var.workload_identity]
}

run "workload_identity_rejects_a_scope_broader_than_a_vault" {
  command = plan

  variables {
    workload_identity = {
      enable              = true
      name                = "acme-parameters"
      resource_group_name = "acme-prod"
      location            = "eastus"
      oidc_issuer_url     = "https://eastus.oic.prod-aks.azure.com/tenant/cluster/"
      key_vault_ids       = ["/subscriptions/sub/resourceGroups/acme-prod"]
    }
  }

  expect_failures = [var.workload_identity]
}
