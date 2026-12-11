################################################################################
#
# standard-docker-repository
#   Creates one standard Docker Artifact Registry repository with immutable
#   tags and cleanup policies.
#
# versions.tf
#   Terraform and Google provider versions, pinned to the upstream module.
#
################################################################################

terraform {
  required_version = "= 1.14.7"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "= 8.12.0"
    }
  }
}
