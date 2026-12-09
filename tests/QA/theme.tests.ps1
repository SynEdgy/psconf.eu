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

    It 'treats WebP images and PDF documents as binary in Git' -Tag @('WebP', 'PDF') {
        $binaryPaths = Get-ChildItem -LiteralPath $sourceTheme -File -Recurse |
            Where-Object { $_.Extension -in @('.webp', '.pdf') } |
            ForEach-Object { $_.FullName.Substring($projectRoot.Length + 1) }
        $attributes = @(& git -C $projectRoot check-attr text -- $binaryPaths)

        $LASTEXITCODE | Should -Be 0
        $attributes.Count | Should -Be $binaryPaths.Count

        foreach ($attribute in $attributes) {
            $attribute | Should -Match ': text: unset$'
        }
    }

    It 'contains WebP images with intact RIFF chunks' -Tag 'WebP' {
        foreach ($themeDirectory in @($sourceTheme, $releaseTheme)) {
            $webpFiles = @(Get-ChildItem -LiteralPath $themeDirectory -Filter '*.webp' -File -Recurse)
            $webpFiles.Count | Should -BeGreaterThan 0

            foreach ($webpFile in $webpFiles) {
                $bytes = [System.IO.File]::ReadAllBytes($webpFile.FullName)
                $reason = "WebP image '$($webpFile.FullName)' must not be changed by text encoding or newline conversion"

                $bytes.Length | Should -BeGreaterOrEqual 12 -Because $reason
                [System.Text.Encoding]::ASCII.GetString($bytes, 0, 4) |
                    Should -BeExactly 'RIFF' -Because $reason
                [System.Text.Encoding]::ASCII.GetString($bytes, 8, 4) |
                    Should -BeExactly 'WEBP' -Because $reason
                ([System.BitConverter]::ToUInt32($bytes, 4) + 8L) |
                    Should -Be $bytes.LongLength -Because $reason

                $offset = 12L
                $hasImage = $false

                while ($offset -lt $bytes.LongLength) {
                    ($offset + 8) | Should -BeLessOrEqual $bytes.LongLength -Because $reason
                    $chunkType = [System.Text.Encoding]::ASCII.GetString($bytes, $offset, 4)
                    $chunkSize = [System.BitConverter]::ToUInt32($bytes, $offset + 4)
                    $nextOffset = $offset + 8 + $chunkSize + ($chunkSize % 2)

                    $nextOffset | Should -BeLessOrEqual $bytes.LongLength -Because $reason

                    if ($chunkType -eq 'VP8X') {
                        $chunkSize | Should -Be 10 -Because $reason
                    }

                    if ($chunkType -in @('VP8 ', 'VP8L')) {
                        $hasImage = $true
                    }

                    $offset = $nextOffset
                }

                $hasImage | Should -BeTrue -Because $reason
            }
        }
    }

    It 'uses content-versioned URLs for theme WebP images' -Tag 'WebP' {
        $templateFiles = @(
            Get-ChildItem -LiteralPath (Join-Path $sourceTheme 'templates') -Filter '*.html' -File -Recurse
        )
        $templateFiles += Get-Item -LiteralPath (Join-Path $sourceTheme 'style.css')

        foreach ($templateFile in $templateFiles) {
            $content = Get-Content -LiteralPath $templateFile.FullName -Raw
            $imageReferences = [regex]::Matches(
                $content,
                '(?<asset>assets/[^"''()\s?]+\.webp)(?:\?v=(?<version>[0-9a-f]{12}))?'
            )

            foreach ($imageReference in $imageReferences) {
                $assetPath = Join-Path $sourceTheme (
                    $imageReference.Groups['asset'].Value.Replace('/', [System.IO.Path]::DirectorySeparatorChar)
                )
                $expectedVersion = (Get-FileHash -LiteralPath $assetPath -Algorithm SHA256).
                    Hash.Substring(0, 12).ToLowerInvariant()

                $imageReference.Groups['version'].Value |
                    Should -BeExactly $expectedVersion -Because (
                        "'$($templateFile.Name)' must not reuse a cached URL after a WebP image changes"
                    )
            }
        }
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
