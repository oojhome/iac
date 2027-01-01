# Agent guidance

This repo manages `oojhome` GitHub repositories and rulesets as code. Current scope is GitHub repositories/rulesets only.

- Config is authored with Terranix (`versions.nix`, `repos.nix`, `repositories.nix`, `rulesets.nix`, `imports.nix`, imported by `default.nix`) and evaluated/applied through OpenTofu via `nix develop` and the flake's `init`/`plan`/`apply` apps. Don't hand-edit `config.tf.json`; it is generated and gitignored.
- `GITHUB_TOKEN` comes from `gh auth token`; the token needs `admin:org` and `repo` scopes. Check with `gh auth status`. Never commit tokens or state files.
- State is local and unencrypted in `terraform.tfstate` (gitignored) and can contain sensitive values. Remote state migration is a TODO blocked on backend choice; do not use CI or another machine for apply until migrated.
- `repos.nix` is the single repository table; repositories and required status checks are generated from it. Keep Terraform resource keys stable.
- `github_repository` resources are imported from existing repos; changing repository names/visibility should be deliberate.
- `imports.nix` holds temporary bootstrap import blocks for existing GitHub repositories and rulesets. Keep them until remote state migration is complete.
- Repositories and rulesets use `lifecycle.prevent_destroy = true`; there is no `destroy` recipe or flake app. Intentional destructive actions require manual OpenTofu work after removing the lifecycle guard.
- Every repository in `repos.nix` gets one `protect-main` ruleset under `github_repository_ruleset.main["<key>"]`; `required_status_checks` is emitted only when `required_checks` is non-empty. Keep the `moved` blocks from historical ruleset addresses until remote state migration is complete.
- `oojhome` is on GitHub Free; repository rulesets require public repos, so repositories in `repos.nix` are public. Keep plaintext secrets out of all repos.
- Run `just check` before committing; commits follow Conventional Commits.
