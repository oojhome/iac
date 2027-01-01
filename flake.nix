{
  description = "oojhome infrastructure as code";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    terranix = {
      url = "github:terranix/terranix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ inputs.terranix.flakeModule ];
      systems = [ "x86_64-linux" ];

      perSystem =
        { config, pkgs, ... }:
        let
          scripts = config.terranix.terranixConfigurations.default.result.scripts;
        in
        {
          terranix = {
            exportApps = false;
            exportPackages = false;
            exportDevShells = false;
            terranixConfigurations.default = {
              modules = [ ./default.nix ];
              terraformWrapper.package = pkgs.opentofu;
              workdir = ".";
            };
          };

          apps = {
            init = {
              program = scripts.init;
              meta.description = "Initialize the OpenTofu working directory";
            };
            plan = {
              program = scripts.plan;
              meta.description = "Show planned OpenTofu changes";
            };
            apply = {
              program = scripts.apply;
              meta.description = "Apply OpenTofu changes";
            };
          };

          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              just
              nixfmt-tree
              opentofu
            ];
          };

          formatter = pkgs.nixfmt-tree;
        };
    };
}
