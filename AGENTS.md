# Agents

This repository is a Terraform module that wraps `clefsure.scalr.io/clefsure/artifact-registry-repository/google` version `0.1.0`. It creates one standard Docker Artifact Registry repository.

## Contract

Hold these unless the user changes them:

- One repository per module instance. The upstream `repositories` argument is a one-element list. Do not add a list or map of repositories.
- `format` is `DOCKER`. `mode` is `STANDARD_REPOSITORY`.
- Inputs are only `name`, `location`, `description`, and `immutable_tags`. `immutable_tags` defaults to `true`.
- `project_id` comes from `data.google_client_config.current.project`. Do not add a project variable.
- Do not add inputs for IAM, labels, logging, scanning, format, mode, or cleanup. Scanning stays `INHERITED`. IAM and labels stay unset.
- Terraform `= 1.14.7` and `hashicorp/google` `= 8.12.0`, matching the upstream module.

Cleanup policies live in `local.cleanup_policies` in `main.tf`. They are a product decision. Changing a policy id, action, age, or keep count requires the same change in `README.md`.

Current policies:

- `delete-untagged`: DELETE untagged versions older than `30d`.
- `keep-recent-versions`: KEEP the 20 most recent versions of each package.

A version is deleted only when it matches a delete policy and no keep policy. Immutable tags block deletion of tagged versions, so this module has no tagged delete policy. Docker cleanup also keeps images a surviving parent manifest still references. `keep_count` counts versions (index, platform manifest, attestation), not logical releases.

The upstream module cannot set cleanup dry-run. Policies are active on apply. Say that if you change them.

## Files

| File | Contents |
| --- | --- |
| `main.tf` | Cleanup locals, provider project, upstream module call |
| `variables.tf` | The four inputs and their validation |
| `outputs.tf` | `id`, `name`, `location`, `project_id` |
| `versions.tf` | Terraform and provider pins |
| `README.md` | Consumer contract, including the cleanup table |

Every `.tf` file starts with the header below. No header line may exceed 80 characters. The description lines use `#` plus three spaces. A blank line follows the closing border.

```
################################################################################
#
# standard-docker-repository
#   One or two sentences, wrapped so the whole line stays within 80 characters.
#
# <filename>
#   What this file contains, wrapped the same way.
#
################################################################################
```

Check headers from the clefsure terraform tree:

```bash
python3 ../terraform/.scripts/check-tf-headers.py .
terraform fmt -check -recursive
```

`terraform init` needs credentials that can read `clefsure.scalr.io`. Do not commit `.terraform/` or a dependency lock file; the lock belongs to the root module that calls this one.

Match the upstream module's HCL style: aligned `=` within a block, validation `condition` and `error_message`, variable descriptions without a trailing period, output descriptions with one.
