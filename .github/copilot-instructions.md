# Copilot Instructions for `psconf.eu`

## Repository purpose

- Maintain the native `PSConfEU Block` WordPress theme used by psconf.eu.
- Treat `source\` as the canonical theme source.
- Build, package, and validate the theme through `.\build.ps1`.
- Automatically deploy successful `main` builds to the WordPress.com staging
  site only.
- Promote staging to production manually with the WordPress.com
  staging-to-production workflow.

## Build conventions

- Use the Sampler entry point for all build and test workflows.
- Change workflow composition in `build.yaml`.
- Keep repository-specific tasks under `.build\tasks\`.
- Keep generated releases, packages, test results, and restored modules under
  `output\`.
- Never place deployment credentials or WordPress.com tokens in the
  repository.

## Deployment safety

- The GitHub workflow publishes a `wpcom` artifact only for successful pushes
  to `main`.
- Configure the WordPress.com GitHub Deployment against the staging site and
  `/wp-content/themes/psconfeu-block`.
- Do not connect this automatic workflow directly to the production site.
- Production publication is an explicit WordPress.com staging-to-production
  operation after staging acceptance.
