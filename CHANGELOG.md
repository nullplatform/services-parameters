# Changelog

Releases of this repository are cut by release-please and listed above this
point. Everything below is the history of
[nullplatform/parameters-provider](https://github.com/nullplatform/parameters-provider),
where this package lived until it moved here to ship as a worker image.

## [1.3.1](https://github.com/nullplatform/services-parameters/compare/v1.3.0...v1.3.1) (2026-12-17)


### Bug Fixes

* **deps:** bump alpine from 3.24 to 3.25 ([1cf16b1](https://github.com/nullplatform/services-parameters/commit/1cf16b1eac41d6278fe1b0983e1d3c0dc752894d))

## [1.3.0](https://github.com/nullplatform/services-parameters/compare/v1.2.0...v1.3.0) (2026-12-10)


### Features

* **azure-key-vault:** authenticate with AKS Workload Identity ([75a6110](https://github.com/nullplatform/services-parameters/commit/75a61109580ef09c7d050583bfeef5bce13b6313))
* **azure-key-vault:** authenticate with AKS Workload Identity ([8a4a5ec](https://github.com/nullplatform/services-parameters/commit/8a4a5ec60a81072b1b24899c19251fbba7cddbf3))
* **azure-key-vault:** create the workload identity in the requirements spec ([f5fd77b](https://github.com/nullplatform/services-parameters/commit/f5fd77b43be32c8c3852eb94fc26d63d0de96a84))

## [1.2.0](https://github.com/nullplatform/services-parameters/compare/v1.1.1...v1.2.0) (2026-11-25)


### Features

* **hashicorp-vault:** make the auth mount configurable (setup.auth_path) ([d97b27a](https://github.com/nullplatform/services-parameters/commit/d97b27aaf6a7abbb352d5a01352f9dc2027a5f0e))
* **hashicorp-vault:** make the auth mount configurable (setup.auth_path) ([35480f9](https://github.com/nullplatform/services-parameters/commit/35480f9e419de415411ca1acfc5570f6fa5c1e8e))


### Bug Fixes

* **hashicorp-vault:** cap the raw login body in LOGIN_FAILED and cover the login log ([849dde7](https://github.com/nullplatform/services-parameters/commit/849dde7d643134a0f2a9ae93e41dff18c7cd02eb))

## [1.1.1](https://github.com/nullplatform/services-parameters/compare/v1.1.0...v1.1.1) (2026-11-16)


### Bug Fixes

* **deps:** bump actions/checkout from 4 to 7 ([#9](https://github.com/nullplatform/services-parameters/issues/9)) ([1ea05da](https://github.com/nullplatform/services-parameters/commit/1ea05dae9f46d3adac9be6699434d5dc6f09e06e))

## [1.1.0](https://github.com/nullplatform/services-parameters/compare/v1.0.1...v1.1.0) (2026-11-03)


### Features

* keep the bash package, published as the &lt;version&gt;-bash image ([498b9bf](https://github.com/nullplatform/services-parameters/commit/498b9bfa90e64601f0c3c66c2ad90ccf3ee52fff))
* the parameters worker in TypeScript, beside the bash package ([004fe27](https://github.com/nullplatform/services-parameters/commit/004fe2716abe39cf98c97f3942016190f34c18f9))

## [1.0.1](https://github.com/nullplatform/services-parameters/compare/v1.0.0...v1.0.1) (2026-11-02)


### Bug Fixes

* **deps:** bump actions/checkout from 4 to 7 ([36a971f](https://github.com/nullplatform/services-parameters/commit/36a971fa17f9cd330d73c97db9e88ba0bd9d7c84))
* **deps:** bump actions/checkout from 4 to 7 ([8a49eb7](https://github.com/nullplatform/services-parameters/commit/8a49eb7808160bf74e26dde6260f8e3282aeea8f))

## 1.0.0 (2026-10-30)


### Features

* add Azure Key Vault parameter provider (REST/curl) ([parameters-provider#8](https://github.com/nullplatform/parameters-provider/pull/8)) ([5306d8e](https://github.com/nullplatform/services-parameters/commit/5306d8eb88a05d8ddbba657423a27e16f8d6f414))
* add GCP Secret Manager parameter provider (REST/curl) ([d45c0e8](https://github.com/nullplatform/services-parameters/commit/d45c0e8585f9e979cf3b7d6d4f948eb237562af7))
* add HashiCorp Vault parameter provider ([97f27d6](https://github.com/nullplatform/services-parameters/commit/97f27d6796d9d8df5e0039ec04d0b6d8d6f54127))
* import parameters-provider and ship it as a worker image ([2ae1e80](https://github.com/nullplatform/services-parameters/commit/2ae1e80fdfa6ef70ab218366f7f32b34df9815c9))


### Bug Fixes

* authenticate HashiCorp Vault login against the configured Enterprise namespace ([parameters-provider#13](https://github.com/nullplatform/parameters-provider/pull/13)) ([56e24b6](https://github.com/nullplatform/services-parameters/commit/56e24b6e6dc133712e556f08019741e11a763bd9))
* remove broken unreferenced tofu files from aws-secrets-manager/specs and fmt locals ([3af2829](https://github.com/nullplatform/services-parameters/commit/3af2829b7d30286e4ea2457941675aa1e4431797))
* rename aws-secrets-manager requeriments spec dir to requirements ([parameters-provider#10](https://github.com/nullplatform/parameters-provider/pull/10)) ([a4e4345](https://github.com/nullplatform/services-parameters/commit/a4e434514e7f2a52262dc81c10be0244d2cf6b16))
* rename HashiCorp Vault namespace field label to Namespace ([parameters-provider#11](https://github.com/nullplatform/parameters-provider/pull/11)) ([2b5d1e7](https://github.com/nullplatform/services-parameters/commit/2b5d1e77387bbcd844b28b91a54c3d7e99b40689))
* repair PR CI — checkout submodules, drop stale go job, shellcheck extensionless scripts ([af0cef5](https://github.com/nullplatform/services-parameters/commit/af0cef5c9faa15ea37c4ca87328c775e48c99c92))
* split HashiCorp Vault namespace/path_prefix and validate store status ([parameters-provider#14](https://github.com/nullplatform/parameters-provider/pull/14)) ([7bd5337](https://github.com/nullplatform/services-parameters/commit/7bd5337e5bc90cbde6eab3c941b4a5ace3579dcb))

## parameters-provider, unreleased at the move

### Added

- Add support to manage (store, retrieve and delete) parameters from GCP Secret Manager, through the Secret Manager REST API with `curl` (no gcloud CLI to install at runtime) and native secret versions.
- Authenticate to GCP Secret Manager with the agent pod's GKE Workload Identity via the metadata server, so no key or secret is handed to the agent; `GCP_ACCESS_TOKEN` overrides it for runs outside GCP.
- Add the GCP Secret Manager install tofu module (`specs/install/`) built on the shared parameter-storage modules, plus a `specs/requirements/` module that grants the agent's Kubernetes service account (Workload Identity Federation principal) or extra members a least-privilege custom role (only the permissions the provider uses; a predefined role is optional) under an IAM condition scoped to the provider's secret name prefix.
- Support user-managed replication for GCP Secret Manager secrets (`replica_locations`) for data-residency requirements.
- Label GCP Secret Manager secrets with the parameter's NRN (`organization_id`/`organization`, `account_id`/`account`, `namespace_id`/`namespace`, `application_id`/`application` and, on scope-level values, `scope_id`/`scope`), following the platform tags of the nullplatform services, for filtering and cost reports.

### Fixed

- Fix the AWS provider deprecation warning when creating the AWS Parameter Store and Secrets Manager IAM requirements.
- Fix the architecture and configuration docs that described the Azure Key Vault provider as using the Azure CLI; it calls the Key Vault REST API with `curl`.

## [0.3.0] - 2026-07-27
### Added

- Add support to manage (store, retrieve and delete) parameters from Azure Key Vault.
- Add the Azure Key Vault install tofu module (`specs/install/`) built on the shared parameter-storage modules, plus a `specs/requirements/` module that assigns the Key Vault Secrets Officer RBAC role to an existing Azure AD service principal (bring-your-own; the client secret is never handled by tofu) and can optionally create the Key Vault itself (`key_vault.enable`, an independent toggle) with the RBAC authorization model and hardened defaults.
- Azure Key Vault store/retrieve/delete operate on secrets through the Key Vault REST API with `curl` (no Azure CLI to install at runtime), authenticating the service principal via an OAuth2 client-credentials token from `AZURE_CLIENT_ID` / `AZURE_CLIENT_SECRET` / `AZURE_TENANT_ID`.

### Fixed

- Fix HashiCorp Vault parameters not being retrievable after being stored on a Vault Enterprise namespace.
- Report a clear error when storing a parameter in HashiCorp Vault fails, instead of silently reporting success.

### Changed

- Configure the HashiCorp Vault namespace and KV path prefix as separate fields.

## [0.2.0] - 2026-07-14
### Added

- Add support to manage (store, retrieve and delete) parameters from HashiCorp Vault.

### Changed

- Read entity slugs from the notification payload and remove the remote calls to the nullplatform API.
- Refactor the AWS Parameter Store and Secrets Manager installation to build on reusable Terraform modules (`parameter_storage_definition`, `parameter_storage_configuration`, and the agent-association module) instead of a bundled local module, adding per-instance provider configuration and opt-in agent notification channels.

## [0.1.0] - 2026-07-03

### Added

- Add support to manage (store and retrieve) parameters from AWS Secret Manager and AWS Parameter store.
