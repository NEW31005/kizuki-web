<# 
kizuki housekeeping: 31_quarantine_unreferenced.ps1
目的:
- 30_find_unreferenced_assets.ps1 の report.json を読み、未参照アセットを安全に隔離。

使い方:
  .\tools\housekeeping\31_quarantine_unreferenced.ps1 -Report .\tools\housekeeping\_reports\UNREF_assets_*\report.json
  # まずは DryRun (既定)。本実行は -Apply

ロールバック:
  .\tools\housekeeping\20_restore_from_quarantine.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)]
  [string]$Report,
  [switch]$Apply
)

$ErrorActionPreference = "Stop"
if(-not (Test-Path $Report)){ throw "Report not found: $Report" }

$repo = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$bucket = Join-Path $repo "Z_QUARANTINE_$stamp\unreferenced\assets"
New-Item -ItemType Directory -Path $bucket -Force | Out-Null

$reportObj = Get-Content $Report -Raw -Encoding UTF8 | ConvertFrom-Json
$unref = @($reportObj.unreferenced_assets) | Where-Object { $_ -and -not ($_ -like '<DECLARED_NOT_FOUND>*') }

$manifest = @()

foreach($rel in $unref){
  $src = Join-Path $repo $rel.Replace('/','\')
  if(Test-Path $src){
    $dst = Join-Path $bucket $rel.Replace('/','\')
    New-Item -ItemType Directory -Path (Split-Path $dst) -Force | Out-Null
    if($Apply){
      Write-Host "Move $rel -> $dst"
      Move-Item -Path $src -Destination $dst -Force
      $manifest += [pscustomobject]@{Type='asset'; RelPath=$rel; From=$src; To=$dst}
    } else {
      Write-Host "[DRYRUN] Move $rel -> $dst"
    }
  } else {
    Write-Host "[SKIP] not found: $rel"
  }
}

if($Apply){
  $mf = Join-Path (Split-Path $bucket) "MANIFEST_unref_assets.json"
  ($manifest | ConvertTo-Json -Depth 4) | Out-File -FilePath $mf -Encoding UTF8
  Write-Host "Manifest saved: $mf"
} else {
  Write-Host "DryRun finished. 本実行は -Apply を付けてね。"
}
