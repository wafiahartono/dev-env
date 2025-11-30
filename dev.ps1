param(
    [ArgumentCompleter(
        {
            param($command, $parameter, $wordToComplete, $ast, $fakeBoundParameters)

            return Get-ChildItem $env:DEV_HOME -Directory -Name -Include "$wordToComplete*"
        }
    )]
    $Project,

    [switch] $LaunchEditor,

    [switch] $SetEnvironment
)

if ($SetEnvironment) {
    Set-EnvironmentProfile $Project
}

$useDevDrive = $false

if ($useDevDrive) {
    $path = Split-Path $env:DEV_HOME -Qualifier
    $vhdx = "$env:USERPROFILE\Dev Drive.vhdx"

    if (!(Test-Path $path)) {
        Write-Host 'Mounting Dev Drive...'

        Start-Process pwsh "-Command `"Mount-DiskImage '$vhdx'`"" -Verb RunAs -WindowStyle Hidden
    }

    $t0 = Get-Date
    while (!(Test-Path $path) -and (((Get-Date) - $t0).TotalSeconds -lt 10)) {
        Start-Sleep -Milliseconds 100
    }

    if (!(Test-Path $path)) {
        Write-Error 'Unable to mount Dev Drive' ; return
    }
}

$root = "$env:DEV_HOME\$Project"

if ($LaunchEditor) {
    Start-Process code "--new-window '$root'" -WindowStyle Hidden
}
else {
    Set-Location $root
}
