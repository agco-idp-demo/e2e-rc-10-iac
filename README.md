# `e2e-rc-10-iac`

Self-serve Google Cloud Terraform repository for **`e2e-rc-10`**.

- **Golden Path:** `ml-modeling`
- **Owner:** `user:default/guest`
- **Environment Directory:** `environments/test`
- **Foundation Modules:** `agco-idp-demo/ai-platform-foundation-modules` (`v1.0.0`)

## GitHub Actions Workflows & Variables

- **Pull Request CI (`.github/workflows/terraform-ci.yaml`):** Runs `terraform fmt -check`, `init -lockfile=readonly`, `validate`, and `plan` against `environments/test` in the `test-plan` GitHub Environment (optional `TERRAFORM_PLAN_SA_WIF` / `TERRAFORM_PLAN_SA` override). **Required Reviewers** MUST be enabled on `test-plan`, but they only gate the plan job as written and protect Environment secrets; they do **not** stop OIDC minting, because a PR branch can drop `environment:` from the workflow. **Residual risk:** until the `sa-iac-runner` Workload Identity binding is restricted by ref/environment ([AGCO-Cloud-Engineering/ce-gcp-foundations-project-factory-modules#8](https://github.com/AGCO-Cloud-Engineering/ce-gcp-foundations-project-factory-modules/issues/8)), any branch pushed by a repo collaborator can impersonate the apply service account (plan falls back to `TERRAFORM_SA_WIF` / `TERRAFORM_SA`), so limit write access to trusted maintainers.
- **Environment Deployment (`.github/workflows/deploy-test.yaml`):** Runs `terraform init`, `validate`, `plan`, and `apply` in the `test` GitHub Environment (restricted to protected branches) on every push to `main` and via post-apply `workflow_dispatch` handoff, storing remote state at `terraform/tenant-iac/e2e-rc-10-iac/test`.
- **Environment Variables (`test` and `test-plan`):** `PROJECT_ID`, `TERRAFORM_SA`, `TERRAFORM_SA_WIF`, `TF_STATE_BUCKET` (populated post-apply by Backstage handoff).
- **Environment-Scoped Module Reader Credentials:** Variable `FOUNDATION_MODULES_APP_CLIENT_ID` and **Environment Secret** `FOUNDATION_MODULES_APP_PRIVATE_KEY` on both `test` and `test-plan` (never as an unguarded repo/org secret, so stripping `environment:` in a PR branch loses secret access). Scoped to a dedicated read-only GitHub App installed **only** on `agco-idp-demo/ai-platform-foundation-modules` (`Contents: Read-only`).
- **GKE Hub Project:** `agco-ws1-pso` (`workspace-e2e-rc-10`)
