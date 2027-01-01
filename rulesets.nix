{ lib, ... }:
let
  repos = import ./repos.nix;

  commonRules = {
    deletion = true;
    non_fast_forward = true;
    required_linear_history = true;

    pull_request = {
      required_approving_review_count = 0;
      dismiss_stale_reviews_on_push = false;
    };
  };

  mkRuleset = repository: requiredChecks: {
    name = "protect-main";
    inherit repository;
    target = "branch";
    enforcement = "active";

    lifecycle.prevent_destroy = true;

    conditions = {
      ref_name = {
        include = [ "~DEFAULT_BRANCH" ];
        exclude = [ ];
      };
    };

    rules =
      commonRules
      // lib.optionalAttrs (requiredChecks != [ ]) {
        required_status_checks = {
          strict_required_status_checks_policy = true;
          required_check = map (context: { inherit context; }) requiredChecks;
        };
      };
  };

  basicRepos = lib.filterAttrs (_: repo: repo.required_checks == [ ]) repos;
in
{
  resource.github_repository_ruleset.gitops_main = mkRuleset "\${github_repository.gitops.name}" repos.gitops.required_checks;

  resource.github_repository_ruleset.basic_main = {
    for_each = lib.mapAttrs (key: _: "\${github_repository.${key}.name}") basicRepos;
  }
  // mkRuleset "\${each.value}" [ ];
}
