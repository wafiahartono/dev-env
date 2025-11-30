# dev-env

A collection of my PowerShell scripts that help me manage my development environments before I knew [mise](https://mise.jdx.dev/).

## EnvironmentManager

Set up your environment variables using profiles.

### Usage

1. Copy the `EnvironmentManager` module folder to your PowerShell's module directory.

2. Configure your profiles in `config.ps1`.

   `@programs` set your tool instance. This also set the `PROGRAM_ROOT_<PROGRAM NAME>` env var so that you can reference it later in the entries. Just make sure to use a Script Block that returns a value. See `ProgramManager` below and `config.ps1` for example.

3. `Set-EnvironmentProfile <profile>`

## ProgramManager

Switch between development tools, or any programs, versions.

### Usage

1. Copy the `ProgramManager` module folder to your PowerShell's module directory.

2. Configure your tool names and their path in `config.ps1`.

   Tip: Use `wgmanage` script to easily create a "symlink" (technically a directory junction) for programs installed with WinGet.

3. `Set-ProgramInstance <tool> <version>`

4. `Get-ProgramInstance <tool>`

   Lists installed tool versions. Or use `-Path` switch to list install path instead.

## wgmanage.ps1

Useful for people with OCD.

```
wgmanage <Command> <Package>

Arguments
   [-Command] <Command>    Command name (CreateLink, RemovePathEntry, SetIcon, SetSize)
   [-Package] <Package>    WinGet package name

Available commands:
   CreateLink
   Create link (HardLink for file, Junction for directory) to the package.

   RemovePathEntry
   Remove path entry created by the default package installation.

   SetIcon
   Set the icon for Installed apps or Control Panel's Programs and Features entry.

   SetSize
   Set the app size  for Installed apps or Control Panel's Programs and Features entry.
```

## dev.ps1

`cd` into your project, set your environment profile, launch your editor, and mounts your [Dev Drive](https://learn.microsoft.com/en-us/windows/dev-drive/) (if applicable).

```
dev <Project> [OPTIONS]

Arguments:
   [-Project] <Project>    Project name (your project directory name located in $env:DEV_HOME)

Options:
   -LaunchEditor     Launch your code editor (code)
   -SetEnvironment   Set your environment profile named <Project> using EnvironmentManager
```

## Microsoft.PowerShell_profile.ps1

My custom PowerShell prompt.

It basically prints the prompt as two lines. The first line is blue colored working directory prefixed with either "home" if you are in your home directory, or "dev" if you are in your "dev directory" (set with `DEV_HOME` env variable). The drive letter is omitted if you are in either one of those.

The second line is the command input prefixed with green colored "$".
