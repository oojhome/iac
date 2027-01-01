set positional-arguments

# Show available recipes
default:
    @just --list

# Initialize the OpenTofu working directory
init:
    nix run .#init

# Format Nix files
format:
    treefmt --walk git

# Validate formatting and configuration
check:
    nix flake check
    treefmt --ci --walk git
    nix run .#init
    nix develop . --command tofu validate

# Show planned changes
plan:
    nix run .#plan

# Apply changes
apply:
    nix run .#apply
