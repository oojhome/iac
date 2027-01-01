# iac

OpenTofu/Terraform for the `oojhome` organization, authored with Terranix.

Current scope is GitHub repository settings and branch rulesets:

- repository settings for the repositories in `repos.nix`
- `main` branch protection/rulesets for those repositories
- required status checks declared per repository in `repos.nix`

Later: Cloudflare DNS, backup buckets, external hosts, and GitHub App wiring.

## Layout

- `versions.nix`: Terraform version, required providers, provider config
- `repos.nix`: single repository data table (name, description, visibility, required checks)
- `repositories.nix`: `github_repository` resources generated from `repos.nix`
- `rulesets.nix`: one `protect-main` ruleset per repository generated from `repos.nix`, with `required_status_checks` emitted when `required_checks` is non-empty
- `imports.nix`: temporary bootstrap imports for existing GitHub repositories and rulesets
- `default.nix`: imports the modules above
- `flake.nix`: Terranix/flake-parts configuration and OpenTofu wrapper

`config.tf.json` is generated and gitignored.

## Usage

```sh
nix develop
nix run nixpkgs#gh -- auth status
export GITHUB_TOKEN="$(nix run nixpkgs#gh -- auth token)"
just init
just plan
just apply
```

The GitHub provider requires a token with `admin:org` and `repo` scopes. Verify the login and scopes with `gh auth status` before exporting `GITHUB_TOKEN`.

State is stored in a local, unencrypted `terraform.tfstate` that is gitignored. It can contain sensitive values; do not commit or share it. Migration to a remote state backend is a TODO blocked on choosing that backend. Do not apply from CI or another machine until state is migrated.

## Notes

- Managed repositories and rulesets set `lifecycle.prevent_destroy = true`, and there is no `destroy` recipe or flake app. Intentional destructive actions require manual OpenTofu work after removing the lifecycle guard.
- `imports.nix` contains temporary bootstrap `import` blocks for existing GitHub repositories and rulesets. `rulesets.nix` maps the old ruleset addresses with `moved` blocks. Keep both until remote state migration is complete.
- `oojhome` is on GitHub Free, which only allows repository rulesets on **public** repositories. All repositories in `repos.nix` are public; keep plaintext secrets out. If any repo must be private, move the org to GitHub Team/Pro or accept that rulesets cannot be enforced there.
- `required_approving_review_count = 0` is intentional for a solo org: PRs are still required, but self-approval is not possible on GitHub.
