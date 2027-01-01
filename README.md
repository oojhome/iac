# iac

OpenTofu/Terraform for the `oojhome` organization, authored with Terranix.

Currently manages:

- repository settings for `oojhome/.github`, `oojhome/gitops`, `oojhome/iac`, `oojhome/docs`, `oojhome/k8s`, and `oojhome/containers`
- `main` branch protection/rulesets for those repositories
- required status checks (`checks`, `commits`) for `oojhome/gitops`

Later: Cloudflare DNS, backup buckets, external hosts, and GitHub App wiring.

## Layout

- `versions.nix`: Terraform version, required providers, provider config
- `repositories.nix`: repository resources and imports
- `rulesets.nix`: branch rulesets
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
- `oojhome` is on GitHub Free, which only allows repository rulesets on **public** repositories. `gitops`, `iac`, `docs`, `k8s`, `containers`, and `.github` are public; their encrypted secrets are safe to commit, but keep plaintext secrets out. If any repo must be private, move the org to GitHub Team/Pro or accept that rulesets cannot be enforced there.
- `required_approving_review_count = 0` is intentional for a solo org: PRs are still required, but self-approval is not possible on GitHub.
