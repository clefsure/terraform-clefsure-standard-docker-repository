################################################################################
#
# standard-docker-repository
#   Creates one standard Docker Artifact Registry repository with immutable
#   tags and cleanup policies.
#
# outputs.tf
#   Identifiers for the single repository this module creates.
#
################################################################################

output "id" {
  description = "Repository id in the form projects/{{project}}/locations/{{location}}/repositories/{{name}}."
  value       = module.repository.repository_ids["${var.location}/${var.name}"]
}

output "name" {
  description = "Repository id, the last component of the repository name."
  value       = var.name
}

output "location" {
  description = "Region or multi-region where the repository was created."
  value       = var.location
}

output "project_id" {
  description = "Project that owns the repository, taken from the Google provider configuration."
  value       = data.google_client_config.current.project
}
