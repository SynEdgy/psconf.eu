# Deployment

The repository builds and validates the `PSConfEU Block` theme with Sampler.
Successful merges to `main` are published automatically to the WordPress.com
staging site. Production is updated only by promoting the accepted staging
site through WordPress.com.

## Release flow

```text
Pull request
  -> Sampler build, package, and tests
Merge to main
  -> Sampler build, package, and tests
  -> GitHub artifact named wpcom
  -> automatic WordPress.com staging deployment
Acceptance on staging
  -> manual WordPress.com staging-to-production sync
```

The workflow never deploys directly to production.

## WordPress.com connection

In the staging site's **Hosting > Deployments** settings:

1. Connect the `SynEdgy/psconf.eu` GitHub repository.
2. Select branch `main`.
3. Set the destination directory to
   `/wp-content/themes/psconfeu-block`.
4. Enable automatic deployments.
5. Select advanced deployment mode and choose
   `.github/workflows/wpcom.yml`.

WordPress.com deploys only successful push-triggered runs for the selected
branch. The workflow publishes the required artifact named `wpcom`, containing
only the built theme files.

Do not connect this workflow to the production site. After staging acceptance,
use the WordPress.com staging-to-production operation and its backup and
database-selection safeguards.

## Local workflows

Restore the Sampler dependencies once:

```powershell
.\build.ps1 -ResolveDependency -Tasks noop
```

Build and validate the theme:

```powershell
.\build.ps1 -Tasks build
.\build.ps1 -Tasks package
.\build.ps1 -Tasks test
```

Generated files:

| Path | Purpose |
| --- | --- |
| `output\release\psconfeu-block\` | Theme files supplied to WordPress.com |
| `output\packages\psconfeu-block-<version>.zip` | Installable theme package |
| `output\testResults\` | Pester results |
