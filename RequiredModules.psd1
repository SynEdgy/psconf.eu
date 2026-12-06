@{
    InvokeBuild         = 'latest'
    PSScriptAnalyzer    = 'latest'
    Pester              = 'latest'
    ModuleBuilder       = 'latest'
    ChangelogManagement = 'latest'
    Sampler             = @{
        Version    = 'latest'
        Parameters = @{
            AllowPrerelease = $true
        }
    }
    'powershell-yaml'   = 'latest'
}
