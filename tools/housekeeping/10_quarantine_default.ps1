<# 
────────────────────────────────────────────
kizuki housekeeping: 10_quarantine_default.ps1
変更点ヘッダー
- 再生成可能な生成物/キャッシュ/IDE設定を “隔離フォルダ” へ移動。
- 削除ではなく移動。復元は 20_restore_from_quarantine.ps1 で完全可逆。

既知の注意
- Flutter/各プラットフォームのビルド成果物のみ対象。assets/やlib/は触らない。
- 初回は DryRun でプレビューしてから実行を推奨。
────────────────────────────────────────────
#>

param(
  [switch]$DryRun = $true
)

$ErrorActionPreference = "Stop"
$repo = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$bucket = Join-Path $repo "Z_QUARANTINE_$stamp"
New-Item -ItemType Directory -Path $bucket -Force | Out-Null

# 隔離対象（トップレベル・よくある生成物/キャッシュ）
$targets = @(
  "build",
  ".dart_tool",
  ".idea",
  ".vscode",
  "android\build",
  "android\.gradle",
  "ios\Pods",
  "ios\DerivedData",
  "macos\Pods",
  "linux\build",
  "windows\build",
  "web\.dart_tool"
)

$manifest = @()
foreach($rel in $targets){
  $full = Join-Path $repo $rel
  if(Test-Path $full){
    $dest = Join-Path $bucket $rel
    $destDir = Split-Path $dest
    New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    if($DryRun){
      Write-Host "[DRYRUN] Move $rel -> $dest"
    } else {
      Write-Host "Move $rel -> $dest"
      Move-Item -Path $full -Destination $dest -Force
      $manifest += [pscustomobject]@{RelPath=$rel; From=$full; To=$dest}
    }
  }
}

# ログ & マニフェスト
if(-not $DryRun){
  $mf = Join-Path $bucket "MANIFEST.json"
  ($manifest | ConvertTo-Json -Depth 4) | Out-File -FilePath $mf -Encoding UTF8
  Write-Host "Manifest saved: $mf"
} else {
  Write-Host "DryRun finished. 実行するには -DryRun:$false を指定して再実行してね。"
}
