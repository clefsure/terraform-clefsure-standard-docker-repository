################################################################################
#
# standard-docker-repository
#   Creates one standard Docker Artifact Registry repository with immutable
#   tags and cleanup policies.
#
# variables.tf
#   Name, location, description, and the immutable tags flag.
#
################################################################################

variable "name" {
  description = "Repository id, unique within the project and location. This is the last component of the repository resource name"
  type        = string

  validation {
    condition     = can(regex("^[a-z](?:[a-z0-9-]{0,61}[a-z0-9])?$", var.name))
    error_message = "Repository name must match ^[a-z](?:[a-z0-9-]{0,61}[a-z0-9])?$: a lowercase letter, then lowercase letters, digits, or hyphens, 1-63 characters, and no trailing hyphen."
  }
}

variable "location" {
  description = "Region or multi-region where the repository is created, such as us-central1 or us"
  type        = string

  validation {
    condition     = can(regex("^[a-z](?:[a-z0-9-]*[a-z0-9])?$", var.location))
    error_message = "Location must be a lowercase Artifact Registry location such as us-central1 or us."
  }
}

variable "description" {
  description = "Description stored on the repository. Omit it to leave the description empty"
  type        = string
  default     = null
}

variable "immutable_tags" {
  description = "When true, an existing tag cannot be moved to another digest. Defaults to true"
  type        = bool
  default     = true
}
