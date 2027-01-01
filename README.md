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
- `imports.nix`: bootstrap/recovery imports for existing GitHub repositories and rulesets
- `default.nix`: Terranix module entry point importing `versions.nix`, `imports.nix`, `repositories.nix`, and `rulesets.nix`; `repos.nix` is imported by `repositories.nix` and `rulesets.nix`, not `default.nix`
- `flake.nix`: Terranix/flake-parts configuration and explicit `init`/`plan`/`apply` apps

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

Run commands from the repository root. `just` recipes execute in this file's directory, but direct `nix run .#init`, `nix run .#plan`, and `nix run .#apply` use the current directory because Terranix `workdir` is `.`. The flake exports only the `init`, `plan`, and `apply` apps; there is no default app or package and no `destroy` recipe or app. `nix run .` and `nix run .#default` are not apply entry points.

The GitHub provider requires a token with `admin:org` and `repo` scopes. Verify the login and scopes with `gh auth status` before exporting `GITHUB_TOKEN`.

State is stored in a local, unencrypted `terraform.tfstate` that is gitignored. It can contain sensitive values; do not commit or share it. Migration to a remote state backend is a TODO blocked on choosing that backend. Do not apply from CI or another machine until state is migrated.

## Workflow

### Add a repository

1. Add a key and metadata entry to `repos.nix` (`name`, `description`, `visibility`, `required_checks`). Keep the key stable: it becomes `github_repository.<key>` and `github_repository_ruleset.main["<key>"]`.
2. For a new GitHub repository, no import block is needed; OpenTofu creates it. Current resources do not set `auto_init`, and the provider default is `false`, so a new repository starts empty without an initial commit. Push an initial commit to create the default branch before relying on `~DEFAULT_BRANCH` ruleset enforcement.
3. For an existing GitHub repository, add an import block in `imports.nix` with `to = "github_repository.<key>"` and `id = "<repo-name>"`. If the repository already has a `protect-main` ruleset, also add a ruleset import; find its ID with:

```sh
gh api repos/oojhome/<repo-name>/rulesets --jq '.[] | "\(.id) \(.name)"'
```

Then add `to = "github_repository_ruleset.main[\"<key>\"]"` with `id = "<repo-name>:<ruleset-id>"`. If the repository has no ruleset yet, no ruleset import is needed.

Run `just init` and `just plan` from the repository root, review the plan, then `just apply` when intended.

### Add required status checks

Set `required_checks` for the repository key in `repos.nix`, for example `required_checks = [ "checks" "commits" ];`. A non-empty list emits a `required_status_checks` block with `strict_required_status_checks_policy = true`; each string must match the exact GitHub check or job context name, not the workflow file name. An empty list omits the block. Changing checks updates the existing ruleset in place without changing its address or requiring an import.

### Ruleset IDs, imports, and recovery

`imports.nix` is bootstrap/recovery only. It is not tied to state backend migration. `rulesets.nix` contains `moved` blocks for historical ruleset addresses; they track address history independently and should not be removed just because the backend changes.

If state is lost or rebuilt, list remote repositories and rulesets read-only with `gh api` (for example the ruleset query above), add or update `import` blocks for resources that still exist remotely, then run `just init` and `just plan` from the repository root. Confirm the plan imports existing resources and has no unintended create, replace, or destroy actions before applying. If a ruleset was deleted remotely, omit its import block and let OpenTofu create it. If a repository key in `repos.nix` was renamed, add accurate `moved` blocks for both the repository and ruleset addresses rather than silently changing state identity.

## Future providers

- Migrate to a chosen remote state backend with locking and access control before using CI or another machine.
- Pass provider credentials through environment variables, never in Nix modules or generated `config.tf.json` (which is materialized in the Nix store).
- When changing provider constraints, run `nix run .#init -- -upgrade`, review and commit the updated `.terraform.lock.hcl`, and do not hand-edit the lockfile.
- Add `lifecycle.prevent_destroy = true` to new resources by default, add imports for pre-existing resources, and review plans for replacements or destroys.

## Notes

- Managed repositories and rulesets set `lifecycle.prevent_destroy = true`, and there is no `destroy` recipe or flake app. Intentional destructive actions require manual OpenTofu work after removing the lifecycle guard.
- `oojhome` is on GitHub Free, which only allows repository rulesets on **public** repositories. All repositories in `repos.nix` are public; keep plaintext secrets out. If any repo must be private, move the org to GitHub Team/Pro or accept that rulesets cannot be enforced there.
- `required_approving_review_count = 0` is intentional for a solo org: PRs are still required, but self-approval is not possible on GitHub.
- The `iac` repository description in `repos.nix` still mentions DNS/external from earlier scope. Updating it creates an in-place repository metadata change, so apply that separately when intended.
