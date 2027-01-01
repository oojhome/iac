{
  resource.github_repository_ruleset.gitops_main = {
    name = "protect-main";
    repository = "\${github_repository.gitops.name}";
    target = "branch";
    enforcement = "active";

    lifecycle.prevent_destroy = true;

    conditions = {
      ref_name = {
        include = [ "~DEFAULT_BRANCH" ];
        exclude = [ ];
      };
    };

    rules = {
      deletion = true;
      non_fast_forward = true;
      required_linear_history = true;

      pull_request = {
        required_approving_review_count = 0;
        dismiss_stale_reviews_on_push = false;
      };

      required_status_checks = {
        strict_required_status_checks_policy = true;
        required_check = [
          { context = "checks"; }
          { context = "commits"; }
        ];
      };
    };
  };

  resource.github_repository_ruleset.basic_main = {
    for_each = {
      org_github = "\${github_repository.org_github.name}";
      iac = "\${github_repository.iac.name}";
      docs = "\${github_repository.docs.name}";
      k8s = "\${github_repository.k8s.name}";
      containers = "\${github_repository.containers.name}";
    };
    name = "protect-main";
    repository = "\${each.value}";
    target = "branch";
    enforcement = "active";

    lifecycle.prevent_destroy = true;

    conditions = {
      ref_name = {
        include = [ "~DEFAULT_BRANCH" ];
        exclude = [ ];
      };
    };

    rules = {
      deletion = true;
      non_fast_forward = true;
      required_linear_history = true;

      pull_request = {
        required_approving_review_count = 0;
        dismiss_stale_reviews_on_push = false;
      };
    };
  };
}
