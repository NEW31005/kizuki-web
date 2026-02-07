<#
kizuki housekeeping: 37_quarantine_unreferenced_select.ps1

目的:
- report.json の未参照Dartから、名前/パスのフィルタで選んだものだけを隔離。
使い方:
  # プレビュー（動かない）
  .\tools\housekeeping\37_quarantine_unreferenced_select.ps1 -Report "<report.json>" `
      -NameLike "*question*.dart" -PathLike "lib/**"

  # 実行
  .\tools\housekeeping\37_quarantine_unreferenced_select.ps1 -Report "<report.json>" `
      -NameLike "*question*.dart" -PathLike "lib/**" -Apply
引数:
  -NameLike    : ワイルドカード（複数可）
  -NotNameLike : 除外（複数可）
  -PathLike    : パスワイルドカード（複数可）
  -NotPathLike : 除外（複数可）
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][string]$Report,
  [string[]]$NameLike,
  [string[]]$NotNameLike,
  [string[]]$PathLike,
  [string[]]$NotPathLike,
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

$r = Get-Content $Report -Raw -Encoding UTF8 | ConvertFrom-Json
$unref = @($r.unreferenced_dart) | ForEach-Object { To-RelLib $_ } | Where-Object { $_ }

function PassesFilter([string]$rel){
  $name = [IO.Path]::GetFileName($rel)
  $path = $rel

  if($NameLike){
    $ok = $false
    foreach($p in $NameLike){ if($name -like $p){ $ok = $true; break } }
    if(-not $ok){ return $false }
  }
  if($NotNameLike){
    foreach($p in $NotNameLike){ if($name -like $p){ return $false } }
  }
  if($PathLike){
    $ok = $false
    foreach($p in $PathLike){ if($path -like $p){ $ok = $true; break } }
    if(-not $ok){ return $false }
  }
  if($NotPathLike){
    foreach($p in $NotPathLike){ if($path -like $p){ return $false } }
  }
  return $true
}

$targets = $unref | Where-Object { PassesFilter $_ }

if($targets.Count -eq 0){
  Write-Host "No targets matched filters."
  return
}

$stamp  = Get-Date -Format "yyyyMMdd_HHmmss"
$bucket = Join-Path $repo "Z_QUARANTINE_$stamp\unreferenced\dart-select"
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
    $manifest += [pscustomobject]@{ Type='dart-select'; RelPath=$rel; From=$src; To=$dst }
  } else {
    Write-Host "[DRYRUN] Move $rel -> $dst"
  }
}

if($Apply){
  $mf = Join-Path (Split-Path $bucket) "MANIFEST_unref_dart_select.json"
  ($manifest | ConvertTo-Json -Depth 4) | Out-File -FilePath $mf -Encoding UTF8
  Write-Host "Manifest saved: $mf"
} else {
  Write-Host "DryRun finished. 本実行は -Apply を付けてね。"
}
