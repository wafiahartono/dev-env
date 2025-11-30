function Get-Config {
    return Invoke-Expression $PSScriptRoot\config.ps1
}

function Set-EnvironmentProfile {
    param([Parameter(Mandatory)] [string] $Name)

    $config = (Get-Config).profiles.$Name

    if ($null -eq $config) {
        Write-Error "Invalid profile name: $Name" ; return
    }

    $config.'@programs' | ForEach-Object {
        $_ -match '^(?<program>.+):(?<instance>.+)$' | Out-Null

        $program = $Matches.program
        $instance = $Matches.instance

        Set-ProgramInstance $program $instance -ErrorAction Stop

        $root = Get-ProgramInstance $program -Path | Where-Object { $_ -match $instance }

        Set-Item Env:"PROGRAM_ROOT_$($program.ToUpper())" $root
    }

    $config.remove('@programs')

    $config.Keys | ForEach-Object {
        $key = $_
        $value = $config.$key

        if ($value -is [scriptblock]) {
            Set-Item Env:$key (Invoke-Command $value)
        }
        else {
            Set-Item Env:$key $value
        }
    }
}

function NameCompleter {
    param($command, $parameter, $wordToComplete, $ast, $fakeBoundParameters)

    return (Get-Config).profiles.Keys |
        Where-Object { $_ -like "$wordToComplete*" } |
        Sort-Object
}

Register-ArgumentCompleter `
    -CommandName Set-EnvironmentProfile `
    -ParameterName Name `
    -ScriptBlock ${function:NameCompleter}

Export-ModuleMember Set-EnvironmentProfile
