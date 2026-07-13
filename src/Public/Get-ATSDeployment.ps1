function Get-ATSDeployment {
    [CmdletBinding()]
    param()

    $installRoot = $script:ATSDeploy.InstallRoot

    if (-not (Test-Path -LiteralPath $installRoot)) {
        throw "Install root is not accessible: $installRoot"
    }

    Get-ChildItem -LiteralPath $installRoot -Directory |
        ForEach-Object {
            $packageFolder = $_
            $batchFile = Get-ChildItem `
                -LiteralPath $packageFolder.FullName `
                -Filter '*.bat' `
                -File `
                -ErrorAction SilentlyContinue |
                Select-Object -First 1

            $shortcut = Get-ChildItem `
                -LiteralPath $packageFolder.FullName `
                -Filter '*.lnk' `
                -File `
                -ErrorAction SilentlyContinue |
                Select-Object -First 1

            $installerPath = Join-Path `
                $packageFolder.FullName `
                'image\Installer.exe'

            $launchType = $null
            $launchPath = $null

            if ($batchFile) {
                $launchType = 'Batch'
                $launchPath = $batchFile.FullName
            }
            elseif ($shortcut) {
                $launchType = 'Shortcut'
                $launchPath = $shortcut.FullName
            }
            elseif (Test-Path -LiteralPath $installerPath) {
                $launchType = 'Installer'
                $launchPath = $installerPath
            }

            [pscustomobject]@{
                PackageName = $packageFolder.Name
                PackagePath = $packageFolder.FullName
                Status      = if ($launchPath) { 'Ready' } else { 'Incomplete' }
                LaunchType  = $launchType
                LaunchPath  = $launchPath
            }
        }
}