Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-WordPressThemeMetadata {
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory)]
        [System.String]
        $ThemeDirectory
    )

    $stylePath = Join-Path -Path $ThemeDirectory -ChildPath 'style.css'

    if (-not (Test-Path -LiteralPath $stylePath -PathType Leaf)) {
        throw "The WordPress theme stylesheet was not found at '$stylePath'."
    }

    $styleContent = Get-Content -LiteralPath $stylePath -Raw
    $themeName = [regex]::Match($styleContent, '(?mi)^Theme Name:\s*(?<value>.+?)\s*$')
    $version = [regex]::Match($styleContent, '(?mi)^Version:\s*(?<value>.+?)\s*$')

    if (-not $themeName.Success) {
        throw "The Theme Name header was not found in '$stylePath'."
    }

    if (-not $version.Success) {
        throw "The Version header was not found in '$stylePath'."
    }

    return @{
        Name    = $themeName.Groups['value'].Value
        Version = $version.Groups['value'].Value
    }
}

function Test-WordPressThemeSource {
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory)]
        [System.String]
        $ThemeDirectory
    )

    if (-not (Test-Path -LiteralPath $ThemeDirectory -PathType Container)) {
        throw "The WordPress theme source directory was not found at '$ThemeDirectory'."
    }

    foreach ($requiredPath in @(
        'functions.php'
        'style.css'
        'theme.json'
        'parts'
        'templates'
    )) {
        $path = Join-Path -Path $ThemeDirectory -ChildPath $requiredPath

        if (-not (Test-Path -LiteralPath $path)) {
            throw "Required WordPress theme path '$path' was not found."
        }
    }

    $themeJsonPath = Join-Path -Path $ThemeDirectory -ChildPath 'theme.json'
    $null = Get-Content -LiteralPath $themeJsonPath -Raw | ConvertFrom-Json -ErrorAction Stop
    $null = Get-WordPressThemeMetadata -ThemeDirectory $ThemeDirectory
}

function New-WordPressThemeRelease {
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory)]
        [System.String]
        $SourceDirectory,

        [Parameter(Mandatory)]
        [System.String]
        $ReleaseDirectory,

        [Parameter(Mandatory)]
        [System.String]
        $ThemeDirectoryName
    )

    Test-WordPressThemeSource -ThemeDirectory $SourceDirectory

    if (Test-Path -LiteralPath $ReleaseDirectory) {
        Remove-Item -LiteralPath $ReleaseDirectory -Recurse -Force
    }

    $releaseThemeDirectory = Join-Path -Path $ReleaseDirectory -ChildPath $ThemeDirectoryName
    $null = New-Item -Path $releaseThemeDirectory -ItemType Directory -Force

    Get-ChildItem -LiteralPath $SourceDirectory -Force |
        Copy-Item -Destination $releaseThemeDirectory -Recurse -Force

    Test-WordPressThemeSource -ThemeDirectory $releaseThemeDirectory

    return $releaseThemeDirectory
}

function New-WordPressThemePackage {
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory)]
        [System.String]
        $ReleaseDirectory,

        [Parameter(Mandatory)]
        [System.String]
        $PackageDirectory,

        [Parameter(Mandatory)]
        [System.String]
        $ThemeDirectoryName
    )

    $releaseThemeDirectory = Join-Path -Path $ReleaseDirectory -ChildPath $ThemeDirectoryName
    Test-WordPressThemeSource -ThemeDirectory $releaseThemeDirectory
    $metadata = Get-WordPressThemeMetadata -ThemeDirectory $releaseThemeDirectory
    $packagePath = Join-Path -Path $PackageDirectory -ChildPath (
        '{0}-{1}.zip' -f $ThemeDirectoryName, $metadata.Version
    )

    $null = New-Item -Path $PackageDirectory -ItemType Directory -Force
    Remove-Item -LiteralPath $packagePath -Force -ErrorAction Ignore

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::CreateFromDirectory(
        $ReleaseDirectory,
        $packagePath,
        [System.IO.Compression.CompressionLevel]::Optimal,
        $false
    )

    return $packagePath
}

function Confirm-WordPressThemeRelease {
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory)]
        [System.String]
        $ReleaseDirectory,

        [Parameter(Mandatory)]
        [System.String]
        $PackageDirectory,

        [Parameter(Mandatory)]
        [System.String]
        $ThemeDirectoryName
    )

    $releaseThemeDirectory = Join-Path -Path $ReleaseDirectory -ChildPath $ThemeDirectoryName
    Test-WordPressThemeSource -ThemeDirectory $releaseThemeDirectory
    $metadata = Get-WordPressThemeMetadata -ThemeDirectory $releaseThemeDirectory
    $packagePath = Join-Path -Path $PackageDirectory -ChildPath (
        '{0}-{1}.zip' -f $ThemeDirectoryName, $metadata.Version
    )

    if (-not (Test-Path -LiteralPath $packagePath -PathType Leaf)) {
        throw "The WordPress theme package was not found at '$packagePath'."
    }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [System.IO.Compression.ZipFile]::OpenRead($packagePath)

    try {
        $expectedPrefix = "$ThemeDirectoryName/"
        $unexpectedEntries = @(
            $archive.Entries |
                Where-Object FullName -NotLike "$expectedPrefix*"
        )

        if ($unexpectedEntries.Count -gt 0) {
            throw "The package contains entries outside '$expectedPrefix'."
        }

        $styleEntry = $expectedPrefix + 'style.css'

        if (-not ($archive.Entries.FullName -contains $styleEntry)) {
            throw "The package does not contain '$styleEntry'."
        }
    }
    finally {
        $archive.Dispose()
    }

    return @{
        Name        = $metadata.Name
        Version     = $metadata.Version
        ThemePath   = $releaseThemeDirectory
        PackagePath = $packagePath
    }
}

Export-ModuleMember -Function @(
    'Confirm-WordPressThemeRelease'
    'Get-WordPressThemeMetadata'
    'New-WordPressThemePackage'
    'New-WordPressThemeRelease'
    'Test-WordPressThemeSource'
)
