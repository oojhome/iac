{ lib, ... }:
let
  repos = import ./repos.nix;

  defaults = {
    has_issues = true;
    has_projects = false;
    has_wiki = false;
    allow_squash_merge = true;
    allow_merge_commit = false;
    allow_rebase_merge = false;
    delete_branch_on_merge = true;
  };

  mkRepository = repo: {
    inherit (repo) name description visibility;
    inherit (defaults)
      has_issues
      has_projects
      has_wiki
      allow_squash_merge
      allow_merge_commit
      allow_rebase_merge
      delete_branch_on_merge
      ;

    lifecycle.prevent_destroy = true;
  };
in
{
  resource.github_repository = lib.mapAttrs (_: mkRepository) repos;
}
