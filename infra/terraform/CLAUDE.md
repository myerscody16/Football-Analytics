# infra/terraform/

Read `README.md` here for the layout. Rules for working in this folder:

- Run Terraform only through `./tf.sh <env> <stack> <command>`. It pins the backend
  key and var file for the environment so a plan can't point at the wrong state.
- Locally you may `plan` and (after asking) `apply` **dev only**. test and prod are
  applied by `.github/workflows/terraform.yml`; `tf.sh` refuses otherwise.
- Never run `terraform output`, `show`, `state pull` or read `*.tfstate`: state can
  contain sensitive values. Use the outputs listed in `outputs.tf` to know what exists.
- No IDs, emails or secrets in `.tf` or committed `.tfvars`. Personal values go in
  `stacks/<stack>/personal.auto.tfvars` (gitignored) or `TF_VAR_*` in CI.
- Azure resources go in `stacks/platform`; anything that needs the Databricks
  provider goes in `stacks/workspace`. Jobs and code belong in the bundle
  (`databricks/`), not here.
- Names follow `<type>-pitch-<env>` (`stpitch<env>` for storage). UC objects use
  underscores: `sc_pitch_<env>`, `el_pitch_<env>_<name>`, `pitch_<env>`.
- Every new UC securable is `ISOLATED` and bound to its environment's workspace.
- Pin provider major versions. Put `prevent_destroy` on anything that holds data.
- After a change: `terraform fmt -recursive`, then `./tf.sh dev <stack> validate`, then
  ask the `terraform-reviewer` subagent to review. Add a cost note to the PR
  (`cost-check` skill).
