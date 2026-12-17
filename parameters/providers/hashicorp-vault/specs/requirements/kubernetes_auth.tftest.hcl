# kubernetes_manifest dry-runs against the cluster at plan time; the mock
# provider replaces that, so these tests need no cluster.
mock_provider "kubernetes" {}

run "disabled_by_default" {
  command = apply

  assert {
    condition = (
      length(kubernetes_manifest.agent_service_account) == 0
      && length(kubernetes_manifest.token_reviewer_service_account) == 0
      && length(kubernetes_manifest.token_reviewer_binding) == 0
    )
    error_message = "No cluster resource should be created unless kubernetes_auth.enable=true."
  }

  assert {
    condition     = output.agent_service_account == null && output.token_reviewer_service_account == null
    error_message = "Both outputs should be null when disabled."
  }
}

run "enabled_creates_the_agent_sa_and_the_token_reviewer" {
  command = apply

  variables {
    kubernetes_auth = {
      enable                     = true
      agent_namespace            = "nullplatform-tools"
      agent_service_account_name = "nullplatform-agent"
    }
  }

  assert {
    condition     = kubernetes_manifest.agent_service_account[0].manifest.kind == "ServiceAccount"
    error_message = "The agent ServiceAccount should be created by default."
  }

  assert {
    condition = (
      kubernetes_manifest.agent_service_account[0].manifest.metadata.name == "nullplatform-agent"
      && kubernetes_manifest.agent_service_account[0].manifest.metadata.namespace == "nullplatform-tools"
    )
    error_message = "The agent ServiceAccount should take the configured name and namespace."
  }

  assert {
    condition = (
      kubernetes_manifest.token_reviewer_service_account[0].manifest.metadata.name == "vault-auth"
      && kubernetes_manifest.token_reviewer_service_account[0].manifest.metadata.namespace == "nullplatform-tools"
    )
    error_message = "The token reviewer should default to vault-auth in the agent's namespace."
  }

  assert {
    condition = (
      kubernetes_manifest.token_reviewer_binding[0].manifest.kind == "ClusterRoleBinding"
      && kubernetes_manifest.token_reviewer_binding[0].manifest.roleRef.name == "system:auth-delegator"
    )
    error_message = "The token reviewer should be bound to the built-in system:auth-delegator ClusterRole."
  }

  assert {
    condition     = length(kubernetes_manifest.token_reviewer_binding[0].manifest.subjects) == 1
    error_message = "The binding should grant auth-delegator to a single subject."
  }

  assert {
    condition = (
      kubernetes_manifest.token_reviewer_binding[0].manifest.subjects[0].kind == "ServiceAccount"
      && kubernetes_manifest.token_reviewer_binding[0].manifest.subjects[0].name == "vault-auth"
      && kubernetes_manifest.token_reviewer_binding[0].manifest.subjects[0].namespace == "nullplatform-tools"
    )
    error_message = "The binding's only subject should be the token-reviewer ServiceAccount, never the agent's."
  }

  assert {
    condition     = output.agent_service_account == { name = "nullplatform-agent", namespace = "nullplatform-tools" }
    error_message = "agent_service_account should expose the name and namespace to bind in the Vault role."
  }

  assert {
    condition     = output.token_reviewer_service_account == { name = "vault-auth", namespace = "nullplatform-tools" }
    error_message = "token_reviewer_service_account should expose the reviewer's name and namespace."
  }
}

run "skips_the_agent_sa_when_the_chart_manages_it" {
  command = apply

  variables {
    kubernetes_auth = {
      enable                       = true
      agent_namespace              = "nullplatform-tools"
      agent_service_account_name   = "nullplatform-agent"
      create_agent_service_account = false
    }
  }

  assert {
    condition     = length(kubernetes_manifest.agent_service_account) == 0
    error_message = "The agent ServiceAccount should not be created when create_agent_service_account=false."
  }

  assert {
    condition     = length(kubernetes_manifest.token_reviewer_service_account) == 1 && length(kubernetes_manifest.token_reviewer_binding) == 1
    error_message = "The token reviewer and its binding should still be created."
  }

  assert {
    condition     = output.agent_service_account == { name = "nullplatform-agent", namespace = "nullplatform-tools" }
    error_message = "The output should still name the agent ServiceAccount for the Vault role."
  }
}

run "custom_token_reviewer_name_and_namespace" {
  command = apply

  variables {
    kubernetes_auth = {
      enable                              = true
      agent_namespace                     = "nullplatform-tools"
      agent_service_account_name          = "nullplatform-agent"
      token_reviewer_service_account_name = "np-vault-reviewer"
      token_reviewer_namespace            = "vault-system"
    }
  }

  assert {
    condition = (
      kubernetes_manifest.token_reviewer_service_account[0].manifest.metadata.name == "np-vault-reviewer"
      && kubernetes_manifest.token_reviewer_service_account[0].manifest.metadata.namespace == "vault-system"
    )
    error_message = "The token reviewer should take the configured name and namespace."
  }

  assert {
    condition     = kubernetes_manifest.token_reviewer_binding[0].manifest.metadata.name == "np-vault-reviewer-tokenreview-binding"
    error_message = "The binding should be named after the token reviewer."
  }

  assert {
    condition = (
      kubernetes_manifest.token_reviewer_binding[0].manifest.subjects[0].name == "np-vault-reviewer"
      && kubernetes_manifest.token_reviewer_binding[0].manifest.subjects[0].namespace == "vault-system"
    )
    error_message = "The binding's subject should follow the token reviewer's name and namespace."
  }

  assert {
    condition     = kubernetes_manifest.agent_service_account[0].manifest.metadata.namespace == "nullplatform-tools"
    error_message = "The agent ServiceAccount should stay in the agent's namespace."
  }
}

run "rejects_enable_without_the_agent_namespace" {
  command = plan

  variables {
    kubernetes_auth = {
      enable                     = true
      agent_service_account_name = "nullplatform-agent"
    }
  }

  expect_failures = [var.kubernetes_auth]
}

run "rejects_enable_without_the_agent_service_account_name" {
  command = plan

  variables {
    kubernetes_auth = {
      enable          = true
      agent_namespace = "nullplatform-tools"
    }
  }

  expect_failures = [var.kubernetes_auth]
}
