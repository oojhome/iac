{
  org_github = {
    name = ".github";
    description = "oojhome org profile, community health, and reusable workflows";
    visibility = "public";
    required_checks = [ ];
  };

  gitops = {
    name = "gitops";
    description = "Homelab infrastructure, NixOS hosts/guests, images, and deploy config";
    visibility = "public";
    required_checks = [
      "checks"
      "commits"
    ];
  };

  iac = {
    name = "iac";
    description = "OpenTofu/Terraform for oojhome org, DNS, and external infrastructure";
    visibility = "public";
    required_checks = [ ];
  };

  docs = {
    name = "docs";
    description = "oojhome homelab documentation";
    visibility = "public";
    required_checks = [ ];
  };

  k8s = {
    name = "k8s";
    description = "Kubernetes GitOps manifests for the oojhome homelab";
    visibility = "public";
    required_checks = [ ];
  };

  containers = {
    name = "containers";
    description = "Nix OCI image definitions for the oojhome homelab";
    visibility = "public";
    required_checks = [ ];
  };
}
