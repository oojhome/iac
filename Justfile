set positional-arguments

# Just runs recipes from this file's directory (the repo root).
# Direct `nix run .#init|plan|apply` commands use the current directory.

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
