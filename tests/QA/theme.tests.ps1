BeforeAll {
    $projectRoot = Split-Path -Path $PSScriptRoot -Parent
    $projectRoot = Split-Path -Path $projectRoot -Parent
    $sourceTheme = Join-Path -Path $projectRoot -ChildPath 'source'
    $releaseTheme = Join-Path -Path $projectRoot -ChildPath 'output'
    $releaseTheme = Join-Path -Path $releaseTheme -ChildPath 'release'
    $releaseTheme = Join-Path -Path $releaseTheme -ChildPath 'psconfeu-block'
}

Describe 'PSConfEU WordPress theme' {
    It 'contains the required block-theme files and directories' {
        foreach ($requiredPath in @(
            'functions.php'
            'style.css'
            'theme.json'
            'parts'
            'templates'
        )) {
            Join-Path -Path $sourceTheme -ChildPath $requiredPath | Should -Exist
        }
    }

    It 'contains valid theme JSON' {
        {
            Get-Content -LiteralPath (
                Join-Path -Path $sourceTheme -ChildPath 'theme.json'
            ) -Raw | ConvertFrom-Json -ErrorAction Stop
        } | Should -Not -Throw
    }

    It 'declares the expected theme identity and a semantic version' {
        $style = Get-Content -LiteralPath (
            Join-Path -Path $sourceTheme -ChildPath 'style.css'
        ) -Raw

        $style | Should -Match '(?mi)^Theme Name:\s*PSConfEU Block\s*$'
        $style | Should -Match '(?mi)^Version:\s*\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?\s*$'
    }

    It 'builds the same theme content into the release directory' {
        $sourceFiles = Get-ChildItem -LiteralPath $sourceTheme -File -Recurse |
            ForEach-Object {
                $_.FullName.Substring($sourceTheme.Length).TrimStart('\', '/')
            }
        $releaseFiles = Get-ChildItem -LiteralPath $releaseTheme -File -Recurse |
            ForEach-Object {
                $_.FullName.Substring($releaseTheme.Length).TrimStart('\', '/')
            }

        @($releaseFiles | Sort-Object) | Should -Be @($sourceFiles | Sort-Object)
    }

    It 'passes PHP syntax validation when PHP is available' {
        $php = Get-Command -Name php -ErrorAction SilentlyContinue

        if ($null -eq $php) {
            Set-ItResult -Skipped -Because 'PHP is not installed on this machine.'
            return
        }

        foreach ($phpFile in Get-ChildItem -LiteralPath $sourceTheme -Filter '*.php' -Recurse) {
            $result = & $php.Source -l $phpFile.FullName 2>&1

            $LASTEXITCODE | Should -Be 0 -Because ($result -join [Environment]::NewLine)
        }
    }
}
