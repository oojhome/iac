set positional-arguments

# Show available recipes
default:
    @just --list

# Initialize the OpenTofu working directory
init:
    tofu init

# Format Nix and Terraform files
format:
    treefmt --walk git
    tofu fmt -recursive

# Validate formatting and configuration
check:
    treefmt --ci --walk git
    tofu fmt -check -recursive
    tofu validate

# Show planned changes
plan:
    tofu plan

# Apply changes
apply:
    tofu apply
