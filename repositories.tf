locals {
  repository_defaults = {
    has_issues             = true
    has_projects           = false
    has_wiki               = false
    allow_squash_merge     = true
    allow_merge_commit     = false
    allow_rebase_merge     = false
    delete_branch_on_merge = true
  }
}

import {
  to = github_repository.org_github
  id = ".github"
}

resource "github_repository" "org_github" {
  name        = ".github"
  description = "oojhome org profile, community health, and reusable workflows"
  visibility  = "public"

  has_issues             = local.repository_defaults.has_issues
  has_projects           = local.repository_defaults.has_projects
  has_wiki               = local.repository_defaults.has_wiki
  allow_squash_merge     = local.repository_defaults.allow_squash_merge
  allow_merge_commit     = local.repository_defaults.allow_merge_commit
  allow_rebase_merge     = local.repository_defaults.allow_rebase_merge
  delete_branch_on_merge = local.repository_defaults.delete_branch_on_merge
}

import {
  to = github_repository.gitops
  id = "gitops"
}

resource "github_repository" "gitops" {
  name        = "gitops"
  description = "Homelab infrastructure, NixOS hosts/guests, images, and deploy config"
  visibility  = "private"

  has_issues             = local.repository_defaults.has_issues
  has_projects           = local.repository_defaults.has_projects
  has_wiki               = local.repository_defaults.has_wiki
  allow_squash_merge     = local.repository_defaults.allow_squash_merge
  allow_merge_commit     = local.repository_defaults.allow_merge_commit
  allow_rebase_merge     = local.repository_defaults.allow_rebase_merge
  delete_branch_on_merge = local.repository_defaults.delete_branch_on_merge
}

import {
  to = github_repository.iac
  id = "iac"
}

resource "github_repository" "iac" {
  name        = "iac"
  description = "OpenTofu/Terraform for oojhome org, DNS, and external infrastructure"
  visibility  = "private"

  has_issues             = local.repository_defaults.has_issues
  has_projects           = local.repository_defaults.has_projects
  has_wiki               = local.repository_defaults.has_wiki
  allow_squash_merge     = local.repository_defaults.allow_squash_merge
  allow_merge_commit     = local.repository_defaults.allow_merge_commit
  allow_rebase_merge     = local.repository_defaults.allow_rebase_merge
  delete_branch_on_merge = local.repository_defaults.delete_branch_on_merge
}
