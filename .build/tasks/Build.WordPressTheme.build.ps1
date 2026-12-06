param
(
    [Parameter()]
    [System.String]
    $ProjectName = (property ProjectName 'psconfeu-block'),

    [Parameter()]
    [System.String]
    $OutputDirectory = (property OutputDirectory (Join-Path -Path $BuildRoot -ChildPath 'output')),

    [Parameter()]
    [System.Collections.IDictionary]
    $WordPressTheme = (property WordPressTheme @{ }),

    [Parameter()]
    [System.Collections.Hashtable]
    $BuildInfo = (property BuildInfo @{ })
)

$modulePath = Join-Path -Path $PSScriptRoot -ChildPath 'Build.WordPressTheme.build.psm1'
Import-Module -Name $modulePath -Force -ErrorAction Stop

function Get-WordPressThemeSetting {
    param
    (
        [Parameter(Mandatory)]
        [System.String]
        $Name
    )

    $configuration = $WordPressTheme

    if (
        ($null -eq $configuration -or $configuration.Count -eq 0) -and
        $BuildInfo.ContainsKey('WordPressTheme')
    ) {
        $configuration = $BuildInfo['WordPressTheme']
    }

    if (-not $configuration.Contains($Name)) {
        throw "WordPressTheme.$Name must be configured in build.yaml."
    }

    return [System.String] $configuration[$Name]
}

# Synopsis: Copy the canonical WordPress theme into the release directory.
task Build_WordPress_Theme {
    . Set-SamplerTaskVariable -AsNewBuild

    $sourceDirectory = Get-SamplerAbsolutePath `
        -Path (Get-WordPressThemeSetting -Name 'SourceDirectory') `
        -RelativeTo $BuildRoot
    $releaseDirectory = Get-SamplerAbsolutePath `
        -Path (Get-WordPressThemeSetting -Name 'ReleaseDirectory') `
        -RelativeTo $BuildRoot
    $themeDirectoryName = Get-WordPressThemeSetting -Name 'ThemeDirectoryName'

    Write-Build -Color 'DarkGray' -Text "        SourceDirectory = '$sourceDirectory'"
    Write-Build -Color 'DarkGray' -Text "        ReleaseDirectory = '$releaseDirectory'"
    Write-Build -Color 'DarkGray' -Text "        ThemeDirectoryName = '$themeDirectoryName'"

    $releasePath = New-WordPressThemeRelease `
        -SourceDirectory $sourceDirectory `
        -ReleaseDirectory $releaseDirectory `
        -ThemeDirectoryName $themeDirectoryName

    Write-Build -Color 'Green' -Text "WordPress theme release created at '$releasePath'."
}

# Synopsis: Package the released WordPress theme as an installable ZIP archive.
task Package_WordPress_Theme {
    . Set-SamplerTaskVariable

    $releaseDirectory = Get-SamplerAbsolutePath `
        -Path (Get-WordPressThemeSetting -Name 'ReleaseDirectory') `
        -RelativeTo $BuildRoot
    $packageDirectory = Get-SamplerAbsolutePath `
        -Path (Get-WordPressThemeSetting -Name 'PackageDirectory') `
        -RelativeTo $BuildRoot
    $themeDirectoryName = Get-WordPressThemeSetting -Name 'ThemeDirectoryName'
    $packagePath = New-WordPressThemePackage `
        -ReleaseDirectory $releaseDirectory `
        -PackageDirectory $packageDirectory `
        -ThemeDirectoryName $themeDirectoryName

    Write-Build -Color 'Green' -Text "WordPress theme package created at '$packagePath'."
}

# Synopsis: Validate the release directory and installable theme package.
task Confirm_WordPress_Theme_Release {
    . Set-SamplerTaskVariable

    $releaseDirectory = Get-SamplerAbsolutePath `
        -Path (Get-WordPressThemeSetting -Name 'ReleaseDirectory') `
        -RelativeTo $BuildRoot
    $packageDirectory = Get-SamplerAbsolutePath `
        -Path (Get-WordPressThemeSetting -Name 'PackageDirectory') `
        -RelativeTo $BuildRoot
    $themeDirectoryName = Get-WordPressThemeSetting -Name 'ThemeDirectoryName'
    $release = Confirm-WordPressThemeRelease `
        -ReleaseDirectory $releaseDirectory `
        -PackageDirectory $packageDirectory `
        -ThemeDirectoryName $themeDirectoryName

    Write-Build -Color 'Green' -Text (
        "Validated {0} version {1} and package '{2}'." -f
        $release.Name,
        $release.Version,
        $release.PackagePath
    )
}
