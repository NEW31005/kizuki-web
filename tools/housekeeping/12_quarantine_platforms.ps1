<# 
kizuki housekeeping: 12_quarantine_platforms.ps1
目的:
- 当面ビルドしないプラットフォームのプロジェクトフォルダを安全に隔離 (削除ではなく移動)。
- 例: windows / linux / macos / ios を Z_QUARANTINE_* へ退避。Android/Web は残す。

使い方:
  .\tools\housekeeping\12_quarantine_platforms.ps1            # まずはDryRun
  .\tools\housekeeping\12_quarantine_platforms.ps1 -Apply     # 本実行

ロールバック:
  .\tools\housekeeping\20_restore_from_quarantine.ps1
#>

[CmdletBinding()]
param(
  [switch]$Apply,
  [string[]]$Keep = @('android','web')   # 残すプラットフォーム
)

$ErrorActionPreference = "Stop"
$repo = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$bucket = Join-Path $repo "Z_QUARANTINE_$stamp"
New-Item -ItemType Directory -Path $bucket -Force | Out-Null

$all = @('android','ios','linux','macos','windows','web')
$targets = $all | Where-Object { $Keep -notcontains $_ }    # 隔離候補

$manifest = @()

foreach($p in $targets){
  $src = Join-Path $repo $p
  if(Test-Path $src){
    $dst = Join-Path $bucket $p
    New-Item -ItemType Directory -Path (Split-Path $dst) -Force | Out-Null
    if($Apply){
      Write-Host "Move $p -> $dst"
      Move-Item -Path $src -Destination $dst -Force
      $manifest += [pscustomobject]@{Type='platform'; RelPath=$p; From=$src; To=$dst}
    } else {
      Write-Host "[DRYRUN] Move $p -> $dst"
    }
  }
}

if($Apply){
  $mf = Join-Path $bucket "MANIFEST_platforms.json"
  ($manifest | ConvertTo-Json -Depth 4) | Out-File -FilePath $mf -Encoding UTF8
  Write-Host "Manifest saved: $mf"
} else {
  Write-Host "DryRun finished. 本実行は -Apply を付けてね。"
}
