param(
 [string]$OutputDirectory = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'NEXA-Icon-Packs'),
 [string]$CatalogPath = "$PSScriptRoot\catalog.json",
 [string]$LocalIconsDirectory = '',
 [ValidateRange(0,512)][int]$MaxIcons = 0,
 [switch]$OpenFolder
)
$ErrorActionPreference = 'Stop'
function Get-NexaHash([string]$Path) {
 $algorithm = [Security.Cryptography.SHA256]::Create()
 $stream = [IO.File]::OpenRead($Path)
 try { return ([BitConverter]::ToString($algorithm.ComputeHash($stream))).Replace('-','').ToLowerInvariant() }
 finally { $stream.Dispose(); $algorithm.Dispose() }
}

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$all = ConvertFrom-Json -InputObject (Get-Content -LiteralPath $CatalogPath -Raw -Encoding UTF8)
$catalog = @(foreach ($entry in $all) { if ($entry.Category -eq 'Apple') { $entry } })
if ($MaxIcons -gt 0) { $catalog = @($catalog | Select-Object -First $MaxIcons) }
if ($catalog.Count -eq 0) { throw 'No Apple icon entries in catalog.' }
$outputRoot = [IO.Path]::GetFullPath($OutputDirectory)
New-Item -ItemType Directory -Force $outputRoot | Out-Null
$cache = Join-Path $outputRoot 'apple-cache'
New-Item -ItemType Directory -Force $cache | Out-Null
$stage = [IO.Path]::GetFullPath((Join-Path $outputRoot ('stage-'+[Guid]::NewGuid().ToString('N'))))
if (-not $stage.StartsWith($outputRoot.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)) { throw 'Invalid staging path' }
New-Item -ItemType Directory $stage | Out-Null
$icons = New-Object Collections.Generic.List[object]
$failures = New-Object Collections.Generic.List[string]
$sources = New-Object Collections.Generic.List[object]
$totalBytes = 0L
try {
 $index = 0
 foreach ($icon in $catalog) {
  $index++
  Write-Progress -Activity 'NEXA: downloading icons from original sources' -Status "$index / $($catalog.Count): $($icon.Id)" -PercentComplete ([int](100*$index/$catalog.Count))
  try {
   if ($icon.Id -notmatch '^[a-zA-Z0-9_-]{1,80}$' -or $icon.Sha256 -notmatch '^[a-fA-F0-9]{64}$') { throw 'Invalid catalog entry' }
   $fileName = $icon.Id+'.png'
   $cached = Join-Path $cache $fileName
   if ($LocalIconsDirectory) {
    $source = Join-Path ([IO.Path]::GetFullPath($LocalIconsDirectory)) $fileName
    if (-not (Test-Path -LiteralPath $source)) { throw 'Local image missing' }
   } else {
    $uri = [Uri]$icon.Url
    if ($uri.Scheme -ne 'https' -or $uri.Host -ne 'cdn.jim-nielsen.com') { throw 'Unexpected download host' }
    $valid = (Test-Path -LiteralPath $cached) -and ((Get-NexaHash $cached) -eq $icon.Sha256)
    if (-not $valid) {
     $temporary = $cached+'.download'
     try {
      Invoke-WebRequest -Uri $uri.AbsoluteUri -OutFile $temporary -UseBasicParsing -TimeoutSec 30 -UserAgent 'NEXA-Icon-Pack-Downloader/1.0'
      if ((Get-Item -LiteralPath $temporary).Length -gt 8MB -or (Get-NexaHash $temporary) -ne $icon.Sha256) { throw 'Downloaded file failed size/hash check' }
      Move-Item -LiteralPath $temporary -Destination $cached -Force
     } finally { if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force } }
    }
    $source = $cached
   }
   $length = (Get-Item -LiteralPath $source).Length
   if ($length -gt 8MB -or $totalBytes+$length -gt 64MB -or (Get-NexaHash $source) -ne $icon.Sha256) { throw 'Image failed size/hash check' }
   Copy-Item -LiteralPath $source -Destination (Join-Path $stage $fileName)
   $totalBytes += $length
   $icons.Add([ordered]@{Id=$icon.Id;Name=$icon.Name;NameZh=$icon.NameZh;Aliases=@($icon.Aliases);File=$fileName})
   $sources.Add([ordered]@{Id=$icon.Id;SourcePage=$icon.SourcePage;Url=$icon.Url;Sha256=$icon.Sha256})
  } catch { $failures.Add($icon.Id+': '+$_.Exception.Message); Write-Warning ($icon.Id+': '+$_.Exception.Message) }
 }
 Write-Progress -Activity 'NEXA: downloading icons from original sources' -Completed
 if ($icons.Count -eq 0) { throw 'No verified images available. No icon pack created.' }
 [ordered]@{SchemaVersion=1;Id='apple-local';Name='Apple icons from original sources';Icons=@($icons.ToArray())} | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $stage 'manifest.json') -Encoding UTF8
 $sources.ToArray() | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $stage 'SOURCES.json') -Encoding UTF8
 'Images belong to their respective rights holders. The MIT license covers tools only. Source URLs and hashes are recorded in SOURCES.json. This is not an Apple-endorsed product.' | Set-Content -LiteralPath (Join-Path $stage 'NOTICE.txt') -Encoding UTF8
 Add-Type -AssemblyName System.IO.Compression.FileSystem
 $temporaryZip = Join-Path $outputRoot ('pack-'+[Guid]::NewGuid().ToString('N')+'.zip')
 [IO.Compression.ZipFile]::CreateFromDirectory($stage,$temporaryZip)
 $zip = Join-Path $outputRoot 'NEXA-Apple-Icons.zip'
 Move-Item -LiteralPath $temporaryZip -Destination $zip -Force
 $failures.ToArray() | Set-Content -LiteralPath (Join-Path $outputRoot 'download-failures.txt') -Encoding UTF8
 Write-Host ("Created: "+$zip)
 Write-Host ("Verified icons: "+$icons.Count+" / "+$catalog.Count)
 Write-Host 'Import in NEXA: Settings > Ring contents > Choose icon > Import icon pack.'
 if ($failures.Count -gt 0) { Write-Warning 'Some sources were unavailable. See download-failures.txt; running again reuses verified files.' }
 if ($OpenFolder) { Invoke-Item -LiteralPath $outputRoot }
} finally {
 if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
}
