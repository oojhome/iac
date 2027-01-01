# iac

OpenTofu/Terraform for the `oojhome` organization, authored with Terranix.

Currently manages:

- repository settings for the repositories in `repos.nix`
- `main` branch protection/rulesets for those repositories
- required status checks declared per repository in `repos.nix`

Later: Cloudflare DNS, backup buckets, external hosts, and GitHub App wiring.

## Layout

- `versions.nix`: Terraform version, required providers, provider config
- `repos.nix`: single repository data table (name, description, visibility, required checks)
- `repositories.nix`: `github_repository` resources generated from `repos.nix`
- `rulesets.nix`: branch rulesets generated from `repos.nix`
- `imports.nix`: temporary bootstrap imports for existing GitHub resources
- `default.nix`: imports the modules above
- `flake.nix`: Terranix/flake-parts configuration and OpenTofu wrapper

`config.tf.json` is generated and gitignored.

## Usage

```sh
nix develop
export GITHUB_TOKEN="$(nix run nixpkgs#gh -- auth token)"
just init
just plan
just apply
```

The local state file is gitignored. Move to an encrypted remote state backend before using this from CI or another machine.

## Notes

- Managed repositories and rulesets set `lifecycle.prevent_destroy = true`, and there is no `destroy` recipe. Intentional destructive actions require manual OpenTofu work after removing the lifecycle guard.
- The GitHub provider needs `admin:org` and `repo` scopes. The `gh` login used for bootstrap has both.
- `oojhome` is on GitHub Free, which only allows repository rulesets on **public** repositories. All repositories in `repos.nix` are public; keep plaintext secrets out. If any repo must be private, move the org to GitHub Team/Pro or accept that rulesets cannot be enforced there.
- `required_approving_review_count = 0` is intentional for a solo org: PRs are still required, but self-approval is not possible on GitHub.
