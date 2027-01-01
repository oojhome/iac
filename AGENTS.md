# Agent guidance

This repo manages `oojhome` organization settings and external infrastructure as code.

- Config is authored with Terranix (`versions.nix`, `repos.nix`, `repositories.nix`, `rulesets.nix`, `imports.nix`, imported by `default.nix`) and evaluated/applied through OpenTofu via `nix develop` and the flake's `init`/`plan`/`apply` apps. Don't hand-edit `config.tf.json`; it is generated and gitignored.
- `GITHUB_TOKEN` comes from the user's `gh` auth; never commit tokens or state files.
- `repos.nix` is the single repository table; repositories and required status checks are generated from it. Keep Terraform resource keys stable.
- `github_repository` resources are imported from existing repos; changing repository names/visibility should be deliberate.
- Repositories and rulesets use `lifecycle.prevent_destroy = true`; there is no `destroy` recipe. Intentional destructive actions require manual OpenTofu work after removing the lifecycle guard.
- Branch protection and required status checks are generated from `repos.nix`.
- `oojhome` is on GitHub Free; repository rulesets require public repos, so repositories in `repos.nix` are public. Keep plaintext secrets out of all repos.
- Run `just check` before committing; commits follow Conventional Commits.
