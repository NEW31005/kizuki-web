<#
kizuki housekeeping: 33_quarantine_unreferenced_dart.ps1
目的:
- 32_find_unreferenced_dart.ps1 の report.json を読み、未参照Dart候補を安全に隔離。
- 絶対パス/相対パスが混在していても、lib/ 相対に正規化してから処理する。
使い方:
  .\tools\housekeeping\33_quarantine_unreferenced_dart.ps1 -Report "<report.json>"        # DryRun
  .\tools\housekeeping\33_quarantine_unreferenced_dart.ps1 -Report "<report.json>" -Apply # 実行
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)]
  [string]$Report,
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
  $x = $p.Trim() -replace '^\uFEFF',''   # BOM除去
  $x = $x.Replace('\','/')

  # 先頭がリポジトリ絶対パスなら削る
  if($x.StartsWith($repoFwd + "/")){ $x = $x.Substring($repoFwd.Length + 1) }

  # 中に /lib/ を含む絶対パスのときは、そこから後ろを抜き出す
  if($x -match '/lib/'){
    $idx = $x.IndexOf('/lib/')
    $x = $x.Substring($idx + 1)  # 先頭を 'lib/...'
  }

  # 先頭が lib/ でなければ付与
  if($x -notmatch '^lib/'){ $x = "lib/$x" }
  return $x
}

$r = Get-Content $Report -Raw -Encoding UTF8 | ConvertFrom-Json
$entries = @($r.entrypoints) | ForEach-Object { To-RelLib $_ } | Where-Object { $_ }
$unref0  = @($r.unreferenced_dart)
$unref   = $unref0 | ForEach-Object { To-RelLib $_ } | Where-Object { $_ }

# エントリーポイントは念のため除外
$deny = New-Object 'System.Collections.Generic.HashSet[string]'
foreach($e in $entries){ $deny.Add($e) | Out-Null }

$stamp  = Get-Date -Format "yyyyMMdd_HHmmss"
$bucket = Join-Path $repo "Z_QUARANTINE_$stamp\unreferenced\dart"
New-Item -ItemType Directory -Path $bucket -Force | Out-Null

$manifest = @()
foreach($rel in $unref){
  if($deny.Contains($rel)){ continue }

  $src = Join-Path $repo ($rel.Replace('/','\'))
  if(-not (Test-Path $src)){
    Write-Host "[SKIP] not found (rel): $rel"
    continue
    }

  $dst = Join-Path $bucket ($rel.Replace('/','\'))
  New-Item -ItemType Directory -Path (Split-Path $dst) -Force | Out-Null

  if($Apply){
    Write-Host "Move $rel -> $dst"
    Move-Item -Path $src -Destination $dst -Force
    $manifest += [pscustomobject]@{Type='dart'; RelPath=$rel; From=$src; To=$dst}
  } else {
    Write-Host "[DRYRUN] Move $rel -> $dst"
  }
}

if($Apply){
  $mf = Join-Path (Split-Path $bucket) "MANIFEST_unref_dart.json"
  ($manifest | ConvertTo-Json -Depth 4) | Out-File -FilePath $mf -Encoding UTF8
  Write-Host "Manifest saved: $mf"
} else {
  Write-Host "DryRun finished. 本実行は -Apply を付けてね。"
}
