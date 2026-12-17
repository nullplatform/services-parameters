mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_region" {
    defaults = {
      region = "us-east-1"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/nullplatform-secrets"
    }
  }
}

run "disabled_by_default" {
  command = apply

  assert {
    condition     = length(aws_iam_role.this) == 0 && length(aws_iam_role_policy.this) == 0
    error_message = "No role or policy should be created unless iam_role.enable=true."
  }

  assert {
    condition     = length(data.aws_caller_identity.current) == 0 && length(data.aws_region.current) == 0
    error_message = "The account and region should not be looked up when the role is disabled."
  }

  assert {
    condition     = output.iam_role_arn == ""
    error_message = "iam_role_arn should be empty when the role is disabled."
  }
}

run "default_mode_grants_least_privilege_on_the_nullplatform_prefix" {
  command = apply

  variables {
    iam_role = {
      enable = true
      name   = "nullplatform-secrets"
    }
  }

  assert {
    condition     = aws_iam_role.this[0].name == "nullplatform-secrets"
    error_message = "The role should take iam_role.name."
  }

  assert {
    condition     = aws_iam_role_policy.this[0].name == "nullplatform-secrets-policy"
    error_message = "The inline policy should be named after the role."
  }

  assert {
    condition     = jsondecode(aws_iam_role.this[0].assume_role_policy).Statement[0].Principal.AWS == ["arn:aws:iam::123456789012:root"]
    error_message = "Without trusted_principals, only the current account should be able to assume the role."
  }

  assert {
    condition     = length(jsondecode(aws_iam_role_policy.this[0].policy).Statement) == 1
    error_message = "The default mode should hold only the Secrets Manager statement (no KMS)."
  }

  assert {
    condition = toset(jsondecode(aws_iam_role_policy.this[0].policy).Statement[0].Action) == toset([
      "secretsmanager:CreateSecret",
      "secretsmanager:PutSecretValue",
      "secretsmanager:GetSecretValue",
      "secretsmanager:BatchGetSecretValue",
      "secretsmanager:DeleteSecret",
    ])
    error_message = "The policy should hold exactly the five actions the provider uses."
  }

  assert {
    condition     = jsondecode(aws_iam_role_policy.this[0].policy).Statement[0].Resource == "arn:aws:secretsmanager:us-east-1:123456789012:secret:nullplatform/*"
    error_message = "The policy should be limited to the nullplatform/ secrets of the current account and region."
  }

  assert {
    condition     = output.iam_role_arn == "arn:aws:iam::123456789012:role/nullplatform-secrets"
    error_message = "iam_role_arn should be the created role's ARN."
  }
}

run "trusted_principals_replace_the_account_root" {
  command = apply

  variables {
    iam_role = {
      enable             = true
      name               = "nullplatform-secrets"
      trusted_principals = ["arn:aws:iam::123456789012:role/nullplatform-agent"]
    }
  }

  assert {
    condition     = jsondecode(aws_iam_role.this[0].assume_role_policy).Statement[0].Principal.AWS == ["arn:aws:iam::123456789012:role/nullplatform-agent"]
    error_message = "Only the listed principals should be able to assume the role."
  }
}

run "kms_mode_adds_the_key_scoped_to_secrets_manager" {
  command = apply

  variables {
    iam_role = {
      enable      = true
      name        = "nullplatform-secrets"
      mode        = "kms"
      kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111"
    }
  }

  assert {
    condition     = length(jsondecode(aws_iam_role_policy.this[0].policy).Statement) == 2
    error_message = "The kms mode should add a second statement for the customer-managed key."
  }

  assert {
    condition     = jsondecode(aws_iam_role_policy.this[0].policy).Statement[1].Resource == "arn:aws:kms:us-east-1:123456789012:key/11111111-1111-1111-1111-111111111111"
    error_message = "The KMS statement should be limited to kms_key_arn."
  }

  assert {
    condition     = toset(jsondecode(aws_iam_role_policy.this[0].policy).Statement[1].Action) == toset(["kms:Encrypt", "kms:Decrypt", "kms:GenerateDataKey"])
    error_message = "The KMS statement should hold only Encrypt, Decrypt and GenerateDataKey."
  }

  assert {
    condition     = jsondecode(aws_iam_role_policy.this[0].policy).Statement[1].Condition.StringEquals["kms:ViaService"] == "secretsmanager.us-east-1.amazonaws.com"
    error_message = "The key should only be usable through Secrets Manager in the current region."
  }
}

run "rejects_an_enabled_role_without_a_name" {
  command = plan

  variables {
    iam_role = {
      enable = true
      name   = ""
    }
  }

  expect_failures = [var.iam_role]
}

run "rejects_an_unknown_mode" {
  command = plan

  variables {
    iam_role = {
      enable = true
      name   = "nullplatform-secrets"
      mode   = "custom"
    }
  }

  expect_failures = [var.iam_role]
}

run "rejects_kms_mode_without_a_key" {
  command = plan

  variables {
    iam_role = {
      enable = true
      name   = "nullplatform-secrets"
      mode   = "kms"
    }
  }

  expect_failures = [var.iam_role]
}
