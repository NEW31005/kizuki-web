<#
kizuki housekeeping: 35_quarantine_if_unreferenced.ps1

目的:
- 指定した Dart ファイル (例: lib/models/question_model.dart) がプロジェクト内の
  import / export / part から一切参照されていない場合のみ、安全に隔離する。
- 可逆: 20_restore_from_quarantine.ps1 で戻せる。

使い方:
  # まず DryRun（移動しない）
  .\tools\housekeeping\35_quarantine_if_unreferenced.ps1 -RelPath "lib/models/question_model.dart"
  # 未参照と判定されたら本実行
  .\tools\housekeeping\35_quarantine_if_unreferenced.ps1 -RelPath "lib/models/question_model.dart" -Apply
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)]
  [string]$RelPath,
  [switch]$Apply
)

$ErrorActionPreference = "Stop"

# ルートと lib/
$repo   = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$libDir = Join-Path $repo "lib"

# 対象の存在確認
$targetAbs = Join-Path $repo $RelPath
if (-not (Test-Path $targetAbs)) {
  throw "Target not found: $targetAbs"
}

# パス正規化: lib 相対に寄せる（例: lib/models/foo.dart）
$relNormalized = $RelPath.Replace('\','/').TrimStart('/')
if ($relNormalized -notmatch '^lib/') { $relNormalized = "lib/$relNormalized" }
$shortRel = $relNormalized.Substring(4)  # models/...

# package:<name>/ のためのパッケージ名
$pkgName = ""
$pubspecText = Get-Content (Join-Path $repo "pubspec.yaml") -Raw -Encoding UTF8
$line = ($pubspecText -split "`r?`n" | Where-Object { $_ -match '^\s*name:\s*(.+)$' } | Select-Object -First 1)
if ($line) { $pkgName = ($line -replace '^\s*name:\s*','').Trim() }

# 参照候補（lib/…, 短縮, package:）
$candidates = @($relNormalized, $shortRel)
if ($pkgName -ne "") { $candidates += ("package:$pkgName/$shortRel") }

# 自分以外の Dart ファイル
$dartFiles = Get-ChildItem -Path $libDir -Recurse -Filter *.dart -File -Force |
  Where-Object { $_.FullName -ne $targetAbs }

# 参照検出
$refs = @()
foreach ($f in $dartFiles) {
  $text = Get-Content $f.FullName -Raw -Encoding UTF8
  $hit = $false
  foreach ($cand in $candidates) {
    $esc = [regex]::Escape($cand)

    # 'cand' での import/export/part
    $patSingle = "(?im)^\s*(import|export|part)\s+'$esc'\s*;"
    if ($text -match $patSingle) { $hit = $true; break }

    # "cand" での import/export/part（PowerShell の `"` エスケープはバッククォート）
    $patDouble = "(?im)^\s*(import|export|part)\s+`"$esc`"\s*;"
    if ($text -match $patDouble) { $hit = $true; break }
  }
  if ($hit) { $refs += $f.FullName }
}

if ($refs.Count -gt 0) {
  Write-Host "Referenced by $($refs.Count) file(s). Abort move." -ForegroundColor Yellow
  $refs | ForEach-Object { Write-Host "  -> $_" }
  return
}

# 参照なし → 隔離へ
$stamp  = Get-Date -Format "yyyyMMdd_HHmmss"
$bucket = Join-Path $repo "Z_QUARANTINE_$stamp\unreferenced\dart-by-path"
$dstAbs = Join-Path $bucket $relNormalized.Replace('/','\')
New-Item -ItemType Directory -Path (Split-Path $dstAbs) -Force | Out-Null

if ($Apply) {
  Write-Host "Move $relNormalized -> $dstAbs"
  Move-Item -Path $targetAbs -Destination $dstAbs -Force

  $manifest = @([pscustomobject]@{
      Type    = 'dart-by-path'
      RelPath = $relNormalized
      From    = $targetAbs
      To      = $dstAbs
    })
  $mf = Join-Path (Split-Path $bucket) "MANIFEST_unref_dart_by_path.json"
  ($manifest | ConvertTo-Json -Depth 4) | Out-File -FilePath $mf -Encoding UTF8
  Write-Host "Manifest saved: $mf"
} else {
  Write-Host "[DRYRUN] Move $relNormalized -> $dstAbs"
}
