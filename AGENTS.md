# Agent guidance

This repo manages `oojhome` organization settings and external infrastructure as code.

- Use OpenTofu (`tofu`) via `nix develop`; don't hand-edit resources managed here.
- `GITHUB_TOKEN` comes from the user's `gh` auth; never commit tokens or state files.
- `github_repository` resources are imported from existing repos; changing repository names/visibility should be deliberate.
- Branch protection: `gitops` requires `checks` and `commits` status checks; `.github` and `iac` require PRs only for now.
- `oojhome` is on GitHub Free; repository rulesets require public repos, so `gitops`, `iac`, and `.github` are public. Keep plaintext secrets out of all repos.
- Run `just check` before committing; commits follow Conventional Commits.
