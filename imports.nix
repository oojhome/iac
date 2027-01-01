# Bootstrap/recovery imports for existing GitHub resources.
# Keep for state bootstrap/recovery; moved blocks in rulesets.nix track
# historical addresses independently of backend migration.
{
  import = [
    {
      to = "github_repository.org_github";
      id = ".github";
    }
    {
      to = "github_repository.gitops";
      id = "gitops";
    }
    {
      to = "github_repository.iac";
      id = "iac";
    }
    {
      to = "github_repository.docs";
      id = "docs";
    }
    {
      to = "github_repository.k8s";
      id = "k8s";
    }
    {
      to = "github_repository.containers";
      id = "containers";
    }
    {
      to = "github_repository_ruleset.main[\"gitops\"]";
      id = "gitops:30842942";
    }
    {
      to = "github_repository_ruleset.main[\"org_github\"]";
      id = ".github:30842899";
    }
    {
      to = "github_repository_ruleset.main[\"iac\"]";
      id = "iac:30842940";
    }
    {
      to = "github_repository_ruleset.main[\"docs\"]";
      id = "docs:30886103";
    }
    {
      to = "github_repository_ruleset.main[\"k8s\"]";
      id = "k8s:30886105";
    }
    {
      to = "github_repository_ruleset.main[\"containers\"]";
      id = "containers:30886107";
    }
  ];
}
