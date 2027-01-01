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

  rulesetBody = {
    name = "protect-main";
    repository = "\${each.value.repository}";
    target = "branch";
    enforcement = "active";

    lifecycle.prevent_destroy = true;

    conditions = {
      ref_name = {
        include = [ "~DEFAULT_BRANCH" ];
        exclude = [ ];
      };
    };

    rules = commonRules // {
      dynamic.required_status_checks = {
        for_each = "\${length(each.value.required_checks) > 0 ? [each.value.required_checks] : []}";
        content = {
          strict_required_status_checks_policy = true;
          dynamic.required_check = {
            for_each = "\${required_status_checks.value}";
            content = {
              context = "\${required_check.value}";
            };
          };
        };
      };
    };
  };
in
{
  moved = [
    {
      from = "github_repository_ruleset.gitops_main";
      to = "github_repository_ruleset.main[\"gitops\"]";
    }
    {
      from = "github_repository_ruleset.basic_main[\"org_github\"]";
      to = "github_repository_ruleset.main[\"org_github\"]";
    }
    {
      from = "github_repository_ruleset.basic_main[\"iac\"]";
      to = "github_repository_ruleset.main[\"iac\"]";
    }
    {
      from = "github_repository_ruleset.basic_main[\"docs\"]";
      to = "github_repository_ruleset.main[\"docs\"]";
    }
    {
      from = "github_repository_ruleset.basic_main[\"k8s\"]";
      to = "github_repository_ruleset.main[\"k8s\"]";
    }
    {
      from = "github_repository_ruleset.basic_main[\"containers\"]";
      to = "github_repository_ruleset.main[\"containers\"]";
    }
  ];

  resource.github_repository_ruleset.main = {
    for_each = lib.mapAttrs (key: repo: {
      repository = "\${github_repository.${key}.name}";
      required_checks = repo.required_checks;
    }) repos;
  }
  // rulesetBody;
}
