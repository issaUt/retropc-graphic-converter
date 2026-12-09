param(
    [string]$Configuration = "Release",
    [string]$Runtime = "win-x64",
    [bool]$SelfContained = $false
)

$ErrorActionPreference = "Stop"

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
$project = Join-Path $root "MzGraphConvApp\MzRubyConvGui\MzRubyConvGui.csproj"
$publishRoot = Join-Path $root "publish"
$distRoot = Join-Path $root "dist"

if (!(Test-Path $project)) {
    throw "Project file was not found: $project"
}

[xml]$projectXml = Get-Content -LiteralPath $project -Raw
$version = [string]$projectXml.Project.PropertyGroup.Version
if ([string]::IsNullOrWhiteSpace($version)) {
    throw "Project version was not found: $project"
}
$publishDir = Join-Path $publishRoot "MzRubyConvGui-v$version-$Runtime"
$zipPath = Join-Path $distRoot "MzRubyConvGui-v$version-$Runtime.zip"
if (Test-Path -LiteralPath $publishDir) {
    throw "Publish directory already exists: $publishDir"
}
if (Test-Path -LiteralPath $zipPath) {
    throw "Release archive already exists: $zipPath"
}
New-Item -ItemType Directory -Force $publishDir | Out-Null
New-Item -ItemType Directory -Force $distRoot | Out-Null

$selfContainedText = if ($SelfContained) { "true" } else { "false" }

dotnet publish $project `
    -c $Configuration `
    -r $Runtime `
    --self-contained $selfContainedText `
    -o $publishDir
if ($LASTEXITCODE -ne 0) {
    throw "dotnet publish failed with exit code $LASTEXITCODE"
}

$runtimeNote = if ($SelfContained) { "The .NET runtime is bundled." } else { "This build requires .NET 8 Desktop Runtime (x64)." }
$packageReadme = @"
RetroPC Graphic Converter GUI $version

This package contains the Windows GUI only.

Ruby and pngconvMZ.rb are not bundled. Install Ruby separately, then specify
the converter script path in the GUI Settings tab.
GRF (SLASH) output requires pngconvMZ Ruby core 0.1.5 or later.
$runtimeNote

Typical first-run settings:

Ruby:
  ruby

Script:
  path\to\pngconvMZ.rb

For PNG-only use, enable:
  機種専用ファイルを出力しない
For machine-specific file output, leave that option unchecked.
Select GRF (SLASH) for palette and CBLOCK metadata in a single .GRF.BRD file.
The MZ-2500 SLASH grload command is installed separately; it is not bundled.
"@

[System.IO.File]::WriteAllText(
    (Join-Path $publishDir "README.txt"),
    $packageReadme,
    [System.Text.UTF8Encoding]::new($true)
)

Compress-Archive -Path (Join-Path $publishDir "*") -DestinationPath $zipPath -Force

Write-Host "Created package:"
Write-Host $zipPath

