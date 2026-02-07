<#
KIZUKI Quick Emulator Runner (fast & clean)
- 既定 AVD: Kizuki_API36
- 優先デバイスID: emulator-5554（無ければ自動検出）
- 解析は既定で "lib" のみ（誤爆防止・高速化）
使い方:
  .\tools\housekeeping\41_quick_emulator.ps1
  .\tools\housekeeping\41_quick_emulator.ps1 -SkipAnalyze
  .\tools\housekeeping\41_quick_emulator.ps1 -AnalyzeAll
  .\tools\housekeeping\41_quick_emulator.ps1 -NoRun
  .\tools\housekeeping\41_quick_emulator.ps1 -AVD "別名"
#>

[CmdletBinding()]
param(
  [string]$AVD = "Kizuki_API36",
  [switch]$SkipAnalyze,
  [switch]$AnalyzeAll,
  [switch]$NoRun,
  [int]$TimeoutSec = 180
)

$ErrorActionPreference = "Stop"

function Ensure-Cmd($name) {
  if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
    throw "$name が見つかりません。PATH を確認してください。"
  }
}

function Get-RunningEmulatorId {
  $out = (& adb devices) -join "`n"
  $m = [regex]::Match($out, '^(emulator-\d+)\s+(device|offline)', 'Multiline')
  if ($m.Success) { return $m.Groups[1].Value } else { return $null }
}

function Wait-For-Boot([string]$id, [int]$timeoutSec) {
  Write-Host "Waiting for device $id to boot (timeout: $timeoutSec s)..."
  & adb -s $id wait-for-device | Out-Null
  $limit = [DateTime]::UtcNow.AddSeconds($timeoutSec)
  while ([DateTime]::UtcNow -lt $limit) {
    $boot = (& adb -s $id shell getprop sys.boot_completed).Trim()
    if ($boot -eq "1") { return $true }
    Start-Sleep -Seconds 2
  }
  return $false
}

Ensure-Cmd adb
Ensure-Cmd flutter

# 1) 優先ID（5554）→ 他の emulator-XXXX → 無ければ AVD 起動
$preferredId = "emulator-5554"
$id = $null
$out = (& adb devices) -join "`n"
if ($out -match "^$preferredId\s+(device|offline)") {
  $id = $preferredId
  Write-Host "Reuse preferred emulator: $id"
} else {
  $id = Get-RunningEmulatorId
  if ($id) {
    Write-Host "Reuse running emulator: $id"
  } else {
    Write-Host "No running emulator. Launching AVD: $AVD ..."
    flutter emulators --launch $AVD | Out-Null

    # ID出現待ち（最大60秒）
    $limit = [DateTime]::UtcNow.AddSeconds([Math]::Min($TimeoutSec, 60))
    do {
      Start-Sleep -Seconds 2
      $id = Get-RunningEmulatorId
    } while (-not $id -and [DateTime]::UtcNow -lt $limit)

    if (-not $id) { throw "エミュレータIDの検出に失敗しました。AVD名($AVD)や SDK 状態を確認してください。" }
  }
}

# 2) ブート完了待機
if (-not (Wait-For-Boot -id $id -timeoutSec $TimeoutSec)) {
  throw "端末のブートが完了しませんでした（sys.boot_completed != 1）。AVD/マシンスペックを確認してください。"
}

# 3) 解析（スキップ可／既定は lib のみ）
if (-not $SkipAnalyze) {
  if ($AnalyzeAll) {
    flutter analyze
  } else {
    flutter analyze lib
  }
}

# 4) 実行（不要ならスキップ）
if (-not $NoRun) {
  flutter run -d $id
} else {
  Write-Host "Device $id is ready. (NoRun mode)"
}
