# terraform-clefsure-standard-docker-repository

Creates one Google Artifact Registry repository that stores Docker images in standard mode.

The module calls `clefsure.scalr.io/clefsure/artifact-registry-repository/google` at version `0.1.0`. Format is `DOCKER`. Mode is `STANDARD_REPOSITORY`. One module instance manages one repository. The Google provider's project is the project that owns the repository; this module has no `project_id` variable.

Terraform 1.14.7 and hashicorp/google 8.12.0 are required, the same pins as the upstream module. The caller supplies credentials and sets `project` on the provider. The Artifact Registry API must be enabled on that project.

Images are pulled from `{location}-docker.pkg.dev/{project_id}/{name}`.

## Usage

Published source, using the same Scalr layout as the upstream module. The name is this repository name with the `terraform-clefsure-` prefix removed. `version` is a release of this module.

```hcl
module "services" {
  source  = "clefsure.scalr.io/clefsure/standard-docker-repository/google"
  version = "0.1.0"

  name        = "services"
  location    = "us-central1"
  description = "Application images."
}
```

`immutable_tags` defaults to `true`, so a tag cannot be moved onto another digest. Set it to `false` only when tags must move.

```hcl
module "services" {
  source  = "clefsure.scalr.io/clefsure/standard-docker-repository/google"
  version = "0.1.0"

  name           = "services"
  location       = "us-central1"
  immutable_tags = false
}
```

## Cleanup policies

Policies are active. The upstream module has no dry-run switch, so the first apply arms deletion. Artifact Registry runs cleanup on a background job, and a change takes about a day to start removing versions.

A version is deleted when it matches a delete policy and matches no keep policy. A keep policy never deletes anything on its own.

| Policy | Action | Match | Why |
| --- | --- | --- | --- |
| `delete-untagged` | DELETE | Untagged, and older than 30 days | Untagged versions are push debris: digests that never received a tag. Thirty days leaves a month to pull by digest or to recover a build that was not tagged. |
| `keep-recent-versions` | KEEP | The 20 most recent versions of every package | Low-traffic packages stay even when their newest versions are untagged and older than 30 days. The count applies to every package because no package prefix is set. |

`keep_count` counts registry versions, not logical releases. A multi-arch push is an index plus one manifest per platform, and an attestation is another version. Twenty versions is a floor of a handful of recent pushes, not twenty releases.

Two Artifact Registry rules bound what these policies can remove:

- With immutable tags enabled, tagged versions cannot be deleted. The default of this module is immutable tags, so tagged releases stay. There is no delete policy for tagged versions. Turning `immutable_tags` off does not start deleting old tags.
- Docker cleanup does not delete an image that a surviving parent manifest still references. Platform manifests behind a tagged multi-arch index stay. After that parent is gone, the next cleanup run deletes the children.

Untagged referrers that are not children of a parent manifest, such as some provenance attestations, are eligible for `delete-untagged` once they are older than 30 days and outside the newest 20 versions.

## Fixed settings

Vulnerability scanning is `INHERITED`, so the repository follows the project scanning setting.

This module does not set labels, platform logging, or IAM. Add `roles/artifactregistry.reader` and `roles/artifactregistry.writer` outside the module when a principal needs access.

## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `name` | Repository id. Lowercase letter, then lowercase letters, digits, or hyphens; 1–63 characters; no trailing hyphen. | `string` | | yes |
| `location` | Region or multi-region, such as `us-central1` or `us`. | `string` | | yes |
| `description` | Description stored on the repository. | `string` | `null` | no |
| `immutable_tags` | When true, a tag cannot be moved to another digest. | `bool` | `true` | no |

## Outputs

| Name | Description |
| --- | --- |
| `id` | `projects/{{project}}/locations/{{location}}/repositories/{{name}}` |
| `name` | Repository id |
| `location` | Region or multi-region |
| `project_id` | Project from the Google provider |
