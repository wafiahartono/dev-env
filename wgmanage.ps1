using namespace System.Collections.ObjectModel
using namespace System.Management.Automation

param(
    [Parameter(Mandatory)]
    [ValidateSet('CreateLink', 'RemovePathEntry', 'SetIcon', 'SetSize')]
    $Command,

    [Parameter(Mandatory)]
    [ArgumentCompleter(
        {
            param($command, $parameter, $wordToComplete, $ast, $fakeBoundParameters)

            return `
                Get-ChildItem HKCU:Software\Microsoft\Windows\CurrentVersion\Uninstall |
                Where-Object {
                    $pkg = $_.GetValue('WinGetPackageIdentifier')

                    return $pkg -and $pkg -like "$wordToComplete*"
                } |
                ForEach-Object { $_.GetValue('WinGetPackageIdentifier') }
        }
    )]
    $Package
)

dynamicparam {
    $params = [RuntimeDefinedParameterDictionary]::new()

    $pkgFilesCompleter = {
        param($command, $parameter, $wordToComplete, $ast, $fakeBoundParameters)

        $registry = `
            Get-ChildItem HKCU:Software\Microsoft\Windows\CurrentVersion\Uninstall |
            Where-Object {
                $_.GetValue('WinGetPackageIdentifier') -eq $fakeBoundParameters.Package
            }

        return `
            Get-ChildItem $registry.GetValue('InstallLocation') -Recurse -Name |
            Where-Object { $_ -like "$wordToComplete*" }
    }

    if ($Command -eq 'CreateLink') {
        $params.Add('Name', [RuntimeDefinedParameter]::new('Name', [string],
                @(
                    [ParameterAttribute]@{ Mandatory = $true ; Position = 2 }
                )
            ))

        $params.Add('Target', [RuntimeDefinedParameter]::new('Target', [string],
                @(
                    [ParameterAttribute]@{ Mandatory = $true },
                    [ArgumentCompleter]::new($pkgFilesCompleter)
                )
            ))
    }

    if ($Command -eq 'SetIcon') {
        $params.Add('Icon', [RuntimeDefinedParameter]::new('Icon', [string],
                @(
                    [ParameterAttribute]@{ Mandatory = $true ; Position = 2 },
                    [ArgumentCompleter]::new($pkgFilesCompleter)
                )
            ))
    }

    return $params
}

end {
    $registry = `
        Get-ChildItem HKCU:Software\Microsoft\Windows\CurrentVersion\Uninstall |
        Where-Object {
            $_.GetValue('WinGetPackageIdentifier') -eq $PSBoundParameters.Package
        }

    switch ($Command) {
        'CreateLink' {
            $target = Resolve-Path $PSBoundParameters.Target `
                -RelativeBasePath $registry.GetValue('InstallLocation')

            $type = if (Test-Path $target -PathType Leaf) { 'HardLink' } else { 'Junction' }

            New-Item $PSBoundParameters.Name -Target $target -ItemType $type
        }

        'RemovePathEntry' {
            $search = "$([regex]::Escape($registry.GetValue('InstallLocation')));?"

            $env:Path = $env:Path -replace $search, ''

            $paths = (Get-Item HKCU:Environment).GetValue('Path', $null, 'DoNotExpandEnvironmentNames')
            $paths = $paths -replace $search, ''

            Set-ItemProperty HKCU:Environment 'Path' $paths -Type ExpandString
        }

        'SetIcon' {
            $icon = Resolve-Path $PSBoundParameters.Icon `
                -RelativeBasePath $registry.GetValue('InstallLocation')

            Set-ItemProperty $registry.PSPath 'DisplayIcon' $icon
        }

        'SetSize' {
            $size = `
                Get-ChildItem $registry.GetValue('InstallLocation') -Recurse |
                Measure-Object -Sum Length

            Set-ItemProperty $registry.PSPath 'EstimatedSize' ([int]($size.Sum / 1KB)) -Type DWord
        }
    }
}
