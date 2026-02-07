<#
kizuki housekeeping: 13_quarantine_ios_build.ps1

目的:
- iOS ビルドで肥大化する生成物だけを安全に隔離（削除ではなく移動）。
- プロジェクト設定や Swift/ObjC コードは残すので、いつでも Xcode で再生成可能。
- 可逆: 20_restore_from_quarantine.ps1 で元に戻せる。

使い方:
  .\tools\housekeeping\13_quarantine_ios_build.ps1          # DryRun（表示のみ）
  .\tools\housekeeping\13_quarantine_ios_build.ps1 -Apply   # 本実行

注意:
- 次回 iOS をビルドするときは、Xcode または `flutter build ios` の過程で再生成される。
- CocoaPods が必要: macOS 側で `sudo gem install cocoapods` → `pod install`（Flutter が面倒見てくれるケースも多い）
#>

[CmdletBinding()]
param(
  [switch]$Apply
)

$ErrorActionPreference = "Stop"
$repo   = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$iosDir = Join-Path $repo "ios"

if(-not (Test-Path $iosDir)){ Write-Host "ios/ not found. skip."; return }

$stamp  = Get-Date -Format "yyyyMMdd_HHmmss"
$bucket = Join-Path $repo "Z_QUARANTINE_$stamp\ios_build"
New-Item -ItemType Directory -Path $bucket -Force | Out-Null

# 退避対象（再生成可能なものに限定）
$targets = @(
  "ios\Pods",                       # CocoaPods 本体（巨大）
  "ios\.symlinks",                  # Pods のシンボリックリンク
  "ios\Flutter\ephemeral",          # 一時生成物
  "ios\Flutter\App.framework",
  "ios\Flutter\Flutter.framework",
  "ios\Flutter\flutter_export_environment.sh",
  "ios\Flutter\Generated.xcconfig", # 再生成可
  "ios\Flutter\flutter_export_environment.sh",
  "ios\Flutter\Flutter.podspec",
  "ios\build"                       # プロジェクト配下の build（あれば）
)

$manifest = @()

foreach($rel in $targets){
  $src = Join-Path $repo $rel
  if(Test-Path $src){
    $dst = Join-Path $bucket $rel
    New-Item -ItemType Directory -Path (Split-Path $dst) -Force | Out-Null
    if($Apply){
      Write-Host "Move $rel -> $dst"
      Move-Item -Path $src -Destination $dst -Force
      $manifest += [pscustomobject]@{ Type='ios'; RelPath=$rel; From=$src; To=$dst }
    } else {
      Write-Host "[DRYRUN] Move $rel -> $dst"
    }
  }
}

if($Apply){
  $mf = Join-Path $bucket "MANIFEST_ios_build.json"
  ($manifest | ConvertTo-Json -Depth 4) | Out-File -FilePath $mf -Encoding UTF8
  Write-Host "Manifest saved: $mf"
} else {
  Write-Host "DryRun finished. 本実行は -Apply を付けてね。"
}
