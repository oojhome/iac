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
      systems = [
        "aarch64-darwin"
        "x86_64-linux"
      ];

      perSystem =
        { pkgs, ... }:
        {
          terranix = {
            exportDevShells = false;
            terranixConfigurations.default = {
              modules = [ ./default.nix ];
              terraformWrapper.package = pkgs.opentofu;
              workdir = ".";
            };
          };

          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              just
              nixfmt-tree
              opentofu
              tflint
            ];
          };

          formatter = pkgs.nixfmt-tree;
        };
    };
}
