<#
kizuki housekeeping: 20_restore_from_quarantine.ps1  (universal restore)

変更点ヘッダー
- 最新の Z_QUARANTINE_* を自動選択（または -Bucket 指定可）
- バケット配下の あらゆる MANIFEST*.json を自動検出して順次復元
  (MANIFEST.json / MANIFEST_unref_assets.json / MANIFEST_unref_dart*.json / MANIFEST_ios_build.json など)
- 各レコードの From/To/RelPath を柔軟に解釈して「元の場所へ」戻す

既知の注意
- 復元順は基本「深いパスから先」に移動（ディレクトリ競合を減らす）
- 失敗は [WARN] 表示。何度でも再実行可

使い方:
  .\tools\housekeeping\20_restore_from_quarantine.ps1
  .\tools\housekeeping\20_restore_from_quarantine.ps1 -Bucket ".\Z_QUARANTINE_YYYYMMDD_HHMMSS"
#>

[CmdletBinding()]
param(
  [string]$Bucket
)

$ErrorActionPreference = "Stop"

# リポジトリルート
$repo = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path

function Pick-LatestBucket {
  $b = Get-ChildItem -Path $repo -Directory -Filter "Z_QUARANTINE_*" |
       Sort-Object Name -Descending | Select-Object -First 1
  if(-not $b){ throw "No Z_QUARANTINE_* folder found under $repo" }
  return $b.FullName
}

# バケット決定
if([string]::IsNullOrWhiteSpace($Bucket)){
  $Bucket = Pick-LatestBucket
} else {
  $Bucket = (Resolve-Path $Bucket).Path
}

Write-Host "Bucket: $Bucket"

# すべての MANIFEST*.json を収集（ルート直下を優先、ついで深い順）
$manifests = @()
$rootMf = Join-Path $Bucket "MANIFEST.json"
if(Test-Path $rootMf){ $manifests += $rootMf }

$subs = Get-ChildItem -Path $Bucket -Recurse -Filter "MANIFEST*.json" -File |
        Where-Object { $_.FullName -ne $rootMf } |
        Sort-Object FullName
foreach($m in $subs){ $manifests += $m.FullName }

if($manifests.Count -eq 0){
  throw "No manifest found in $Bucket"
}

foreach($mf in $manifests){
  Write-Host "-> Restore manifest: $mf"
  $raw = Get-Content $mf -Raw -Encoding UTF8
  if([string]::IsNullOrWhiteSpace($raw)){ continue }
  $json = $null
  try { $json = $raw | ConvertFrom-Json } catch { Write-Host "[WARN] JSON parse failed: $mf"; continue }

  # レコード配列を抽出（配列 / {moved:[...]} / {items:[...]} / 単一 など）
  $items = @()
  if($json -is [System.Collections.IEnumerable]){
    $items = @($json)
  } elseif($json.PSObject.Properties.Name -contains 'moved'){
    $items = @($json.moved)
  } elseif($json.PSObject.Properties.Name -contains 'items'){
    $items = @($json.items)
  } else {
    $items = @($json)
  }

  # ディープなパスから先に戻す
  $items = $items | Sort-Object {
    $t = $_.To
    if(-not $t -and $_.RelPath){ $t = Join-Path $Bucket ($_.RelPath.Replace('/','\')) }
    if($t){ return -($t.Length) } else { return 0 }
  }

  foreach($it in $items){
    $from = $it.From
    $to   = $it.To
    $rel  = $it.RelPath

    if([string]::IsNullOrWhiteSpace($from) -and $rel){
      $from = Join-Path $repo ($rel.Replace('/','\'))
    }
    if([string]::IsNullOrWhiteSpace($to) -and $rel){
      $to = Join-Path $Bucket ($rel.Replace('/','\'))
    }

    if(-not $to -or -not (Test-Path $to)){
      Write-Host "[WARN] Missing source to restore: $to"
      continue
    }
    $destDir = Split-Path $from
    if(-not (Test-Path $destDir)){ New-Item -ItemType Directory -Path $destDir -Force | Out-Null }

    Write-Host "  Move back: $to -> $from"
    Move-Item -Path $to -Destination $from -Force
  }
}

Write-Host "Restore complete."
