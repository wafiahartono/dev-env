using namespace System
using namespace System.Management.Automation

function prompt {
    $homePath = [regex]::Escape($HOME)
    $devPath = [regex]::Escape($env:DEV_HOME)

    $path = $PWD.Path

    if ($path -match $devPath) {
        $path = $path -replace $devPath, 'dev '
    }
    elseif ($path -match $homePath) {
        $path = $path -replace $homePath, 'home '
    }
    else {
        $path = $path -replace [regex]::Escape($env:SystemDrive), ''
    }

    return "$([char]0x1b)[94m$path$([Environment]::NewLine)$([char]0x1b)[92m`$$([char]0x1b)[39m "
}

Set-Alias sep Set-EnvironmentProfile
Set-Alias gpi Get-ProgramInstance
Set-Alias spi Set-ProgramInstance
