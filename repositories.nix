let
  defaults = {
    has_issues = true;
    has_projects = false;
    has_wiki = false;
    allow_squash_merge = true;
    allow_merge_commit = false;
    allow_rebase_merge = false;
    delete_branch_on_merge = true;
  };

  mkRepository =
    {
      name,
      description,
      visibility,
    }:
    {
      inherit name description visibility;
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
      to = "github_repository_ruleset.gitops_main";
      id = "gitops:30842942";
    }
    {
      to = "github_repository_ruleset.basic_main[\"org_github\"]";
      id = ".github:30842899";
    }
    {
      to = "github_repository_ruleset.basic_main[\"iac\"]";
      id = "iac:30842940";
    }
  ];

  resource.github_repository.org_github = mkRepository {
    name = ".github";
    description = "oojhome org profile, community health, and reusable workflows";
    visibility = "public";
  };

  resource.github_repository.gitops = mkRepository {
    name = "gitops";
    description = "Homelab infrastructure, NixOS hosts/guests, images, and deploy config";
    visibility = "public";
  };

  resource.github_repository.iac = mkRepository {
    name = "iac";
    description = "OpenTofu/Terraform for oojhome org, DNS, and external infrastructure";
    visibility = "public";
  };

  resource.github_repository.docs = mkRepository {
    name = "docs";
    description = "oojhome homelab documentation";
    visibility = "public";
  };

  resource.github_repository.k8s = mkRepository {
    name = "k8s";
    description = "Kubernetes GitOps manifests for the oojhome homelab";
    visibility = "public";
  };

  resource.github_repository.containers = mkRepository {
    name = "containers";
    description = "Nix OCI image definitions for the oojhome homelab";
    visibility = "public";
  };
}
