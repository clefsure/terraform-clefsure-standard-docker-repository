################################################################################
#
# standard-docker-repository
#   Creates one standard Docker Artifact Registry repository with immutable
#   tags and cleanup policies.
#
# main.tf
#   Calls the generic repository module with format, mode, and policies
#   fixed for one standard Docker repository.
#
################################################################################

# Untagged versions older than 30 days are deleted. The newest 20 versions of
# each package are kept anyway. Tagged versions are kept: immutable tags, the
# default, block deletion of tagged versions, and a tagged delete policy would
# start removing release tags if a caller turned that flag off.
locals {
  cleanup_policies = [
    {
      id     = "delete-untagged"
      action = "DELETE"
      condition = {
        tag_state  = "UNTAGGED"
        older_than = "30d"
      }
    },
    {
      id     = "keep-recent-versions"
      action = "KEEP"
      most_recent_versions = {
        keep_count = 20
      }
    },
  ]
}

data "google_client_config" "current" {}

module "repository" {
  source  = "clefsure.scalr.io/clefsure/artifact-registry-repository/google"
  version = "0.1.0"

  project_id = data.google_client_config.current.project

  repositories = [
    {
      name        = var.name
      location    = var.location
      description = var.description
      format      = "DOCKER"
      mode        = "STANDARD_REPOSITORY"
      docker_config = {
        immutable_tags = var.immutable_tags
      }
      cleanup_policies = local.cleanup_policies
      vulnerability_scanning_config = {
        enablement_config = "INHERITED"
      }
    },
  ]
}
