<#
kizuki housekeeping: 34_quarantine_unreferenced_in_dir.ps1
目的:
- report.json の未参照Dartから、指定Prefix配下 (例: lib/models/) だけを選んで隔離。
- 絶対/相対パス混在を lib/ 相対に正規化。
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][string]$Report,
  [Parameter(Mandatory=$true)][string]$Prefix,
  [switch]$Apply
)

$ErrorActionPreference = "Stop"
if(-not (Test-Path $Report)){ throw "Report not found: $Report" }

$repoObj = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$repo    = $repoObj.Path
$repoFwd = $repo.Replace('\','/')
$libDir  = Join-Path $repo "lib"

function To-RelLib([string]$p){
  if([string]::IsNullOrWhiteSpace($p)){ return $null }
  $x = $p.Trim() -replace '^\uFEFF',''
  $x = $x.Replace('\','/')

  if($x.StartsWith($repoFwd + "/")){ $x = $x.Substring($repoFwd.Length + 1) }
  if($x -match '/lib/'){
    $idx = $x.IndexOf('/lib/')
    $x = $x.Substring($idx + 1)
  }
  if($x -notmatch '^lib/'){ $x = "lib/$x" }
  return $x
}

function NormPrefix([string]$p){
  $x = To-RelLib $p
  if($x -notmatch '/$'){ $x = "$x/" }
  return $x
}

$prefix = NormPrefix $Prefix

$r = Get-Content $Report -Raw -Encoding UTF8 | ConvertFrom-Json
$unrefAll = @($r.unreferenced_dart) | ForEach-Object { To-RelLib $_ } | Where-Object { $_ }
$targets  = $unrefAll | Where-Object { $_ -like "$prefix*" }

if($targets.Count -eq 0){
  Write-Host "No unreferenced dart under prefix: $prefix"
  return
}

$stamp  = Get-Date -Format "yyyyMMdd_HHmmss"
$bucket = Join-Path $repo "Z_QUARANTINE_$stamp\unreferenced\dart-in-dir"
New-Item -ItemType Directory -Path $bucket -Force | Out-Null

$manifest = @()
foreach($rel in $targets){
  $src = Join-Path $repo ($rel.Replace('/','\'))
  if(-not (Test-Path $src)){ Write-Host "[SKIP] not found (rel): $rel"; continue }

  $dst = Join-Path $bucket ($rel.Replace('/','\'))
  New-Item -ItemType Directory -Path (Split-Path $dst) -Force | Out-Null

  if($Apply){
    Write-Host "Move $rel -> $dst"
    Move-Item -Path $src -Destination $dst -Force
    $manifest += [pscustomobject]@{ Type='dart-in-dir'; RelPath=$rel; From=$src; To=$dst }
  } else {
    Write-Host "[DRYRUN] Move $rel -> $dst"
  }
}

if($Apply){
  $mf = Join-Path (Split-Path $bucket) "MANIFEST_unref_dart_in_dir.json"
  ($manifest | ConvertTo-Json -Depth 4) | Out-File -FilePath $mf -Encoding UTF8
  Write-Host "Manifest saved: $mf"
} else {
  Write-Host "DryRun finished. 本実行は -Apply を付けてね。"
}
