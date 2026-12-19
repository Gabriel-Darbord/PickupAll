# Local build of PickupAll (LoneWolfYamamoto, MIT) for the ModProfiles manager.
# Upstream source plus one local change (see local\README.md); this script builds it and stages
# artifacts/package/nativePC/plugins/CSharp/PickupAll/PickupAll.dll with its
# manifest (artifacts/package/manifest.json) and pointer (artifacts/package.json),
# in the same shape as our own mods' packages.
# Compile reference: ref/SharpPluginLoader.Core.dll (SPL 2.0.0 release Core,
# copied from HunterTools/vendor/spl-2.0.0; hash checked below).
# SDK: HunterTools' local .NET 8 SDK (this PC has no system-wide SDK).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$coreSha256 = 'de764f893832e0e7b35e239ee20f3bcf14e1f8c9fd3e516a653a9d6ff20bb3c8'
$dotnet = Join-Path $root '..\HunterTools\.tools\dotnet\dotnet.exe'
if (-not (Test-Path -LiteralPath $dotnet)) { throw 'No .NET 8 SDK at ..\HunterTools\.tools\dotnet.' }
$core = Join-Path $root 'ref\SharpPluginLoader.Core.dll'
if (-not (Test-Path -LiteralPath $core)) { throw 'Missing ref\SharpPluginLoader.Core.dll (copy it from HunterTools\vendor\spl-2.0.0).' }
if ((Get-FileHash -LiteralPath $core -Algorithm SHA256).Hash.ToLower() -ne $coreSha256) { throw 'ref\SharpPluginLoader.Core.dll is not the SPL 2.0.0 Core.' }
$env:DOTNET_CLI_HOME = Join-Path $root '.dotnet-home'
$env:DOTNET_CLI_TELEMETRY_OPTOUT = '1'
$env:DOTNET_SKIP_FIRST_TIME_EXPERIENCE = '1'
$env:NUGET_PACKAGES = Join-Path $root '.nuget\packages'
Push-Location $root
try {
    & $dotnet build 'PickupAll.csproj' --configuration Release --nologo
    if ($LASTEXITCODE -ne 0) { throw 'Build failed.' }
    [xml]$csproj = Get-Content 'PickupAll.csproj'
    $version = $csproj.Project.PropertyGroup.Version
    $package = Join-Path $root 'artifacts\package'
    $pluginDir = Join-Path $package 'nativePC\plugins\CSharp\PickupAll'
    if (Test-Path -LiteralPath $package) { Remove-Item -LiteralPath $package -Recurse -Force }
    New-Item -ItemType Directory -Path $pluginDir -Force | Out-Null
    Copy-Item 'bin\Release\net8.0\PickupAll.dll' $pluginDir
    $files = Get-ChildItem -LiteralPath $package -Recurse -File | ForEach-Object {
        $hash = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLower()
        [ordered]@{ relative = $_.FullName.Substring($package.Length + 1).Replace('\', '/'); source = $_.FullName; hash = $hash; sha256 = $hash }
    }
    $manifest = [ordered]@{ schema = 1; packageKind = 'PickupAll'; version = $version; runtimeValidated = $false
        loaderRelease = '2.0.0'; loaderCoreSha256 = $coreSha256; files = @($files) }
    [IO.File]::WriteAllText((Join-Path $package 'manifest.json'), ($manifest | ConvertTo-Json -Depth 5))
    [IO.File]::WriteAllText((Join-Path $root 'artifacts\package.json'), (@{ manifest = (Join-Path $package 'manifest.json') } | ConvertTo-Json))
    Write-Host "Staged PickupAll $version at $pluginDir"
} finally { Pop-Location }
