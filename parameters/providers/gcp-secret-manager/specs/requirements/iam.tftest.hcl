mock_provider "google" {
  # Both google_project lookups (the secrets project and, cross-project, the
  # workload pool's project) answer with this number unless a run overrides it.
  mock_data "google_project" {
    defaults = {
      number = "123456789012"
    }
  }

  mock_resource "google_project_iam_custom_role" {
    defaults = {
      id = "projects/acme-secrets/roles/nullplatformParametersSecretManager"
    }
  }
}

variables {
  project_id = "acme-secrets"
}

run "defaults_grant_the_agent_ksa_a_least_privilege_custom_role" {
  command = apply

  assert {
    condition     = local.members == toset(["principal://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/acme-secrets.svc.id.goog/subject/ns/nullplatform-tools/sa/nullplatform-agent"])
    error_message = "By default the only member should be the agent KSA's Workload Identity principal in the secrets project's pool."
  }

  assert {
    condition     = length(data.google_project.workload_pool) == 0
    error_message = "The pool's project should not be looked up when the pool is in the secrets project."
  }

  assert {
    condition     = length(google_project_iam_custom_role.provider) == 1
    error_message = "The custom role should be created by default."
  }

  assert {
    condition = toset(google_project_iam_custom_role.provider[0].permissions) == toset([
      "secretmanager.secrets.create",
      "secretmanager.secrets.delete",
      "secretmanager.versions.access",
      "secretmanager.versions.add",
    ])
    error_message = "The custom role should hold exactly the four permissions the provider uses (no secrets.list)."
  }

  assert {
    condition     = output.role == "projects/acme-secrets/roles/nullplatformParametersSecretManager"
    error_message = "The granted role should be the custom role."
  }

  assert {
    condition     = output.secret_name_prefix == "projects/123456789012/secrets/nullplatform__"
    error_message = "The condition prefix should use the project number and the default name prefix."
  }

  assert {
    condition = alltrue([
      for binding in values(google_project_iam_member.secret_manager) :
      binding.condition[0].expression == "resource.type == \"cloudresourcemanager.googleapis.com/Project\" || resource.name.startsWith(\"projects/123456789012/secrets/nullplatform__\")"
    ])
    error_message = "Every binding should be limited to the project itself plus the secrets under the prefix."
  }

  assert {
    condition     = alltrue([for binding in values(google_project_iam_member.secret_manager) : binding.role == output.role])
    error_message = "Every binding should grant the module's role."
  }

  assert {
    condition     = length(google_project_service.secretmanager) == 0
    error_message = "The API should not be enabled unless enable_api=true."
  }
}

run "custom_name_prefix_scopes_the_condition" {
  command = apply

  variables {
    name_prefix = "team-a"
  }

  assert {
    condition     = output.secret_name_prefix == "projects/123456789012/secrets/team-a__"
    error_message = "The condition prefix should follow name_prefix."
  }

  assert {
    condition = alltrue([
      for binding in values(google_project_iam_member.secret_manager) :
      strcontains(binding.condition[0].expression, "startsWith(\"projects/123456789012/secrets/team-a__\")")
      && binding.condition[0].title == "nullplatform-team-a-secrets"
    ])
    error_message = "The binding condition should be scoped to the custom prefix."
  }
}

run "custom_namespace_and_service_account" {
  command = apply

  variables {
    kubernetes_service_account = {
      enable    = true
      namespace = "agents"
      name      = "np-agent"
    }
  }

  assert {
    condition     = local.members == toset(["principal://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/acme-secrets.svc.id.goog/subject/ns/agents/sa/np-agent"])
    error_message = "The principal should name the configured namespace and KSA."
  }
}

run "cross_project_pool_looks_up_the_pool_project_number" {
  command = apply

  variables {
    kubernetes_service_account = {
      enable        = true
      workload_pool = "acme-cluster.svc.id.goog"
    }
  }

  override_data {
    target = data.google_project.workload_pool[0]
    values = {
      number = "999999999999"
    }
  }

  assert {
    condition     = length(data.google_project.workload_pool) == 1
    error_message = "The pool's project should be looked up when it differs from the secrets project and no number is given."
  }

  assert {
    condition     = local.members == toset(["principal://iam.googleapis.com/projects/999999999999/locations/global/workloadIdentityPools/acme-cluster.svc.id.goog/subject/ns/nullplatform-tools/sa/nullplatform-agent"])
    error_message = "The principal should use the pool project's number, not the secrets project's."
  }

  assert {
    condition     = output.secret_name_prefix == "projects/123456789012/secrets/nullplatform__"
    error_message = "The condition prefix should still use the secrets project's number."
  }
}

run "cross_project_pool_with_explicit_number_skips_the_lookup" {
  command = apply

  variables {
    kubernetes_service_account = {
      enable                       = true
      workload_pool                = "acme-cluster.svc.id.goog"
      workload_pool_project_number = "555555555555"
    }
  }

  assert {
    condition     = length(data.google_project.workload_pool) == 0
    error_message = "No lookup should happen when workload_pool_project_number is given."
  }

  assert {
    condition     = local.members == toset(["principal://iam.googleapis.com/projects/555555555555/locations/global/workloadIdentityPools/acme-cluster.svc.id.goog/subject/ns/nullplatform-tools/sa/nullplatform-agent"])
    error_message = "The principal should use the explicit pool project number."
  }
}

run "extra_members_with_a_predefined_role" {
  command = apply

  variables {
    kubernetes_service_account = {
      enable = false
    }
    members     = ["serviceAccount:agent@acme-secrets.iam.gserviceaccount.com"]
    custom_role = { enable = false }
    role        = "roles/secretmanager.secretAccessor"
  }

  assert {
    condition     = local.members == toset(["serviceAccount:agent@acme-secrets.iam.gserviceaccount.com"])
    error_message = "With the KSA disabled, only the extra members should be granted."
  }

  assert {
    condition     = length(google_project_iam_custom_role.provider) == 0
    error_message = "No custom role should be created when custom_role.enable=false."
  }

  assert {
    condition     = output.role == "roles/secretmanager.secretAccessor"
    error_message = "The predefined role should be granted."
  }

  assert {
    condition     = google_project_iam_member.secret_manager["serviceAccount:agent@acme-secrets.iam.gserviceaccount.com"].role == "roles/secretmanager.secretAccessor"
    error_message = "The extra member's binding should carry the predefined role."
  }
}

run "ksa_and_extra_members_get_one_binding_each" {
  command = apply

  variables {
    members = ["serviceAccount:agent@acme-secrets.iam.gserviceaccount.com"]
  }

  assert {
    condition     = length(google_project_iam_member.secret_manager) == 2
    error_message = "The KSA principal and the extra member should get one conditional binding each."
  }
}

run "enable_api_enables_secret_manager" {
  command = apply

  variables {
    enable_api = true
  }

  assert {
    condition     = google_project_service.secretmanager[0].service == "secretmanager.googleapis.com"
    error_message = "enable_api=true should enable secretmanager.googleapis.com."
  }

  assert {
    condition     = google_project_service.secretmanager[0].disable_on_destroy == false
    error_message = "Destroying the module should not disable the API."
  }
}

run "rejects_a_prefix_with_the_segment_separator" {
  command = plan

  variables {
    name_prefix = "np__x"
  }

  expect_failures = [var.name_prefix]
}

run "rejects_a_prefix_outside_the_secret_id_charset" {
  command = plan

  variables {
    name_prefix = "team/a"
  }

  expect_failures = [var.name_prefix]
}

run "rejects_a_role_outside_secret_manager" {
  command = plan

  variables {
    custom_role = { enable = false }
    role        = "roles/owner"
  }

  expect_failures = [var.role]
}

run "rejects_an_invalid_custom_role_id" {
  command = plan

  variables {
    custom_role = {
      enable  = true
      role_id = "bad-role-id"
    }
  }

  expect_failures = [var.custom_role]
}

run "rejects_a_workload_pool_without_the_svc_id_goog_suffix" {
  command = plan

  variables {
    kubernetes_service_account = {
      enable        = true
      workload_pool = "acme-cluster"
    }
  }

  expect_failures = [var.kubernetes_service_account]
}

run "rejects_a_non_numeric_pool_project_number" {
  command = plan

  variables {
    kubernetes_service_account = {
      enable                       = true
      workload_pool                = "acme-cluster.svc.id.goog"
      workload_pool_project_number = "acme-cluster"
    }
  }

  expect_failures = [var.kubernetes_service_account]
}
