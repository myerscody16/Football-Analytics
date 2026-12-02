# Environment inputs

Committed, non-sensitive values per environment and stack. Budgets add up to the
$50/month project ceiling (dev 15, test 10, prod 25).

Personal or tenant-specific values are never committed. Supply them as:

- **Locally**: `infra/terraform/stacks/<stack>/personal.auto.tfvars` (gitignored, loaded
  automatically). Copy from `personal.auto.tfvars.example` in the same folder.
- **In CI**: GitHub environment variables exposed as `TF_VAR_*`.
