<#
    ATS-Deploy.ps1
    Autodesk Deployment Manager
    Zehren & Associates
#>

[CmdletBinding(DefaultParameterSetName = 'Menu')]
param(
    [Parameter(ParameterSetName = 'Deploy')]
    [switch]$Deploy,

    [Parameter(ParameterSetName = 'Inventory')]
    [switch]$Inventory,

    [Parameter(ParameterSetName = 'Menu')]
    [switch]$Menu
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

#----------------------------------------------------------
# Load Configuration
#----------------------------------------------------------

$configPath = Join-Path $PSScriptRoot 'Config\ATS-Deploy.json'

if (-not (Test-Path -LiteralPath $configPath)) {
    throw "ATS-Deploy configuration file was not found: $configPath"
}

$config = Get-Content -LiteralPath $configPath -Raw |
ConvertFrom-Json

$script:ATSDeploy = @{
    Company        = $config.Company
    DeploymentRoot = $config.DeploymentRoot

    PrepRoot       = Join-Path $config.DeploymentRoot $config.PrepRoot
    UserRoot       = Join-Path $config.DeploymentRoot $config.UserRoot
    InstallRoot    = Join-Path $config.DeploymentRoot $config.InstallRoot
    PostRoot       = Join-Path $config.DeploymentRoot $config.PostRoot

    LogRoot        = Join-Path $PSScriptRoot 'logs'
    OutputRoot     = Join-Path $PSScriptRoot 'output'
}

#----------------------------------------------------------
# Validate Required Paths
#----------------------------------------------------------

foreach ($localFolder in @(
        $script:ATSDeploy.LogRoot
        $script:ATSDeploy.OutputRoot
    )) {
    if (-not (Test-Path -LiteralPath $localFolder)) {
        New-Item -ItemType Directory -Path $localFolder -Force |
        Out-Null
    }
}

if (-not (Test-Path -LiteralPath $script:ATSDeploy.DeploymentRoot)) {
    throw "Deployment root is not accessible: $($script:ATSDeploy.DeploymentRoot)"
}

#----------------------------------------------------------
# Load Private Functions
#----------------------------------------------------------

Write-Host 'Loading private functions...'

$privatePath = Join-Path $PSScriptRoot 'src\Private'

Get-ChildItem -LiteralPath $privatePath -Filter '*.ps1' -File |
Sort-Object Name |
ForEach-Object {
    Write-Host "  $($_.Name)"
    . $_.FullName
}

#----------------------------------------------------------
# Load Public Functions
#----------------------------------------------------------

Write-Host ''
Write-Host 'Loading public functions...'

$publicPath = Join-Path $PSScriptRoot 'src\Public'

Get-ChildItem -LiteralPath $publicPath -Filter '*.ps1' -File |
Sort-Object Name |
ForEach-Object {
    Write-Host "  $($_.Name)"
    . $_.FullName
}

#----------------------------------------------------------
# Execution
#----------------------------------------------------------

switch ($PSCmdlet.ParameterSetName) {
    'Inventory' {
        Write-Host ''
        Write-Host 'Scanning deployment share...'
        Write-Host ''

        Get-ATSDeployment |
        Format-Table PackageName, Status, LaunchType, LaunchPath -AutoSize
    }

    'Deploy' {
        Write-Host ''
        Write-Host 'Deployment mode coming soon...'
    }

    default {
        Write-Host ''
        Write-Host '==============================================='
        Write-Host ' ATS-Deploy'
        Write-Host ' Autodesk Deployment Manager'
        Write-Host '==============================================='
        Write-Host ''
        Write-Host 'Deployment Root:'
        Write-Host " $($script:ATSDeploy.DeploymentRoot)"
        Write-Host ''

        Get-ATSDeployment |
        Format-Table -AutoSize
    }
}