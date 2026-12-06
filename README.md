# PSConfEU Website

This repository contains the native `PSConfEU Block` WordPress theme used by
[psconf.eu](https://psconf.eu/).

## Repository structure

| Path | Purpose |
| --- | --- |
| `source\` | Canonical WordPress block-theme source |
| `.build\tasks\` | Repository-specific Sampler build tasks |
| `tests\QA\` | Pester source and release validation |
| `docs\` | Maintainer and deployment documentation |
| `output\` | Restored modules, releases, packages, and test results |

## Build

Use the Sampler entry point:

```powershell
.\build.ps1 -ResolveDependency -Tasks noop
.\build.ps1 -Tasks build
.\build.ps1 -Tasks package
.\build.ps1 -Tasks test
```

The package workflow creates an installable theme ZIP under
`output\packages\`.

## Deployment

Successful pushes to `main` are validated and published automatically to the
WordPress.com staging site through the `wpcom` GitHub artifact. Production is
updated manually using the WordPress.com staging-to-production operation.

See [deployment documentation](docs/deployment.md) for configuration and
release details.
