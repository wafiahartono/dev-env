using namespace System

function Get-Config {
    return Invoke-Expression $PSScriptRoot\config.ps1
}

function Get-ProgramInstance {
    param(
        [Parameter(Mandatory)] [string] $Program,
        [switch] $Path
    )

    $config = (Get-Config).programs.$Program
    $root = [Environment]::ExpandEnvironmentVariables($config.root)

    if ($null -eq $config -or !(Test-Path $root)) {
        Write-Error "Invalid program name: $Program" ; return
    }

    $instances = Get-ChildItem $root |
        Where-Object {
            $_.Name -match "^\d+(\.\d+)?$"
        }

    if ($Path) {
        return $instances | Select-Object -ExpandProperty FullName
    }
    else {
        return $instances | Select-Object -ExpandProperty Name
    }
}

function Set-ProgramInstance {
    param(
        [Parameter(Mandatory)][string] $Program,
        [Parameter(Mandatory)][string] $Instance,
        [switch] $Persist
    )

    $config = (Get-Config).programs.$Program
    $root = [Environment]::ExpandEnvironmentVariables($config.root)

    if ($null -eq $config -or !(Test-Path $root)) {
        Write-Error "Invalid program name: $Program" ; return
    }

    $inputInstance = $Instance
    $Instance = Get-ChildItem $root -Name | Where-Object { $_ -match $Instance }

    if (
        $null -eq $Instance -or
        $Instance -isnot [string] -or
        !(Test-Path "$root\$Instance")
    ) {
        Write-Error "Invalid instance for $Program`: $inputInstance" ; return
    }

    $search = "$([regex]::Escape($root))\\(?:[^\\;]+)"

    $env:Path = $env:Path -replace $search, "$root\$Instance"

    if ($Persist) {
        $search = "$([regex]::Escape($config.root))\\(?:[^\\;]+)"

        $paths = (Get-Item HKCU:Environment).GetValue('Path', $null, 'DoNotExpandEnvironmentNames')
        $paths = $paths -replace $search, "$($config.root)\$Instance"

        Set-ItemProperty HKCU:Environment 'Path' $paths -Type ExpandString

        Write-Verbose "$Program -> $Instance (default)"
    }
    else {
        Write-Verbose "$Program -> $Instance"
    }
}

function ProgramCompleter {
    param($command, $parameter, $wordToComplete, $ast, $fakeBoundParameters)

    $configs = (Get-Config).programs

    return $configs.Keys |
        Where-Object {
            $program = $_
            $root = [Environment]::ExpandEnvironmentVariables($configs.$program.root)

            return $program -like "$wordToComplete*" -and (Test-Path $root)
        } |
        Sort-Object
}

function InstanceCompleter {
    param($command, $parameter, $wordToComplete, $ast, $fakeBoundParameters)

    $config = (Get-Config).programs.($fakeBoundParameters.Program)
    $root = [Environment]::ExpandEnvironmentVariables($config.root)

    return Get-ChildItem $root -Name |
        Where-Object {
            $_ -match "^\d+(\.\d+)?$" -and $_ -like "$wordToComplete*"
        }
}

Register-ArgumentCompleter `
    -CommandName Get-ProgramInstance `
    -ParameterName Program `
    -ScriptBlock ${function:ProgramCompleter}

Register-ArgumentCompleter `
    -CommandName Set-ProgramInstance `
    -ParameterName Program `
    -ScriptBlock ${function:ProgramCompleter}

Register-ArgumentCompleter `
    -CommandName Set-ProgramInstance `
    -ParameterName instance `
    -ScriptBlock ${function:InstanceCompleter}

Export-ModuleMember Get-ProgramInstance
Export-ModuleMember Set-ProgramInstance
