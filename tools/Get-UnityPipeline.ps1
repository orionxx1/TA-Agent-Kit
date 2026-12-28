#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$ProjectPath
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $ProjectPath).Path
$graphics = Get-Content -LiteralPath (Join-Path $root 'ProjectSettings/GraphicsSettings.asset') -Raw
$quality = Get-Content -LiteralPath (Join-Path $root 'ProjectSettings/QualitySettings.asset') -Raw

function Get-PipelineGuid([string]$Text, [string]$Field) {
    if ($Text -notmatch "(?m)^\s*$Field\s*:\s*\{([^}]*)\}") {
        throw "Cannot read $Field in Unity text settings."
    }
    $reference = $Matches[1]
    if ($reference -match 'fileID:\s*0\b') { return $null }
    if ($reference -match 'guid:\s*([0-9a-f]{32})\b') { return $Matches[1] }
    throw "Invalid $Field reference."
}

$defaultGuid = Get-PipelineGuid $graphics 'm_CustomRenderPipeline'
$levels = $quality -split '(?m)^  - serializedVersion:' | Select-Object -Skip 1
if (!$levels) { throw 'No quality levels found.' }
$rows = @(
    [pscustomobject]@{ Quality = '(global)'; Source = 'Graphics'; Guid = $defaultGuid }
    foreach ($level in $levels) {
        if ($level -notmatch '(?m)^    name: *([^\r\n]+)') { throw 'Missing quality name.' }
        $levelName = $Matches[1]
        $override = Get-PipelineGuid $level 'customRenderPipeline'
        [pscustomobject]@{
            Quality = $levelName
            Source = $override ? 'Quality' : 'Graphics'
            Guid = $override ?? $defaultGuid
        }
    }
)

$assets = @{}
foreach ($row in $rows) {
    if ($row.Guid) { $assets[$row.Guid] = "Unresolved GUID $($row.Guid)" }
}
if ($assets.Count) {
    $folders = 'Assets', 'Packages' | ForEach-Object { Join-Path $root $_ }
    Get-ChildItem -LiteralPath $folders -Filter '*.asset.meta' -Recurse -File |
        Select-String -Pattern '^guid: ([0-9a-f]{32})$' | ForEach-Object {
            $guid = $_.Matches[0].Groups[1].Value
            if ($assets.ContainsKey($guid)) {
                $assets[$guid] = [IO.Path]::GetRelativePath($root, $_.Path).Replace('\', '/') -replace '\.meta$', ''
            }
        }
}

foreach ($row in $rows) {
    [pscustomobject]@{
        Quality = $row.Quality
        Source = $row.Source
        Pipeline = $row.Guid ? $assets[$row.Guid] : 'Built-in'
    }
}
