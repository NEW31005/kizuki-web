<# 
────────────────────────────────────────────
kizuki housekeeping: 40_verify.ps1
変更点ヘッダー
- flutter clean / pub get / analyze / run を一括実行してログ保存。
- デバイス指定や run スキップも可能。

既知の注意
- Flutter が PATH に通っている必要あり。
────────────────────────────────────────────
#>

param(
  [switch]$NoRun = $false,
  [string]$DeviceId
)

$ErrorActionPreference = "Stop"
$repo = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$logDir = Join-Path $PSScriptRoot "_logs"
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$log = Join-Path $logDir "verify_$stamp.txt"

Set-Location $repo
"=== VERIFY START $stamp ===" | Tee-Object -FilePath $log

# clean
"-> flutter clean" | Tee-Object -FilePath $log -Append
flutter clean 2>&1 | Tee-Object -FilePath $log -Append

# pub get
"-> flutter pub get" | Tee-Object -FilePath $log -Append
flutter pub get 2>&1 | Tee-Object -FilePath $log -Append

# analyze
"-> flutter analyze" | Tee-Object -FilePath $log -Append
flutter analyze 2>&1 | Tee-Object -FilePath $log -Append

if(-not $NoRun){
  $runCmd = "flutter run"
  if($DeviceId){ $runCmd += " -d $DeviceId" }
  "-> $runCmd" | Tee-Object -FilePath $log -Append
  iex $runCmd 2>&1 | Tee-Object -FilePath $log -Append
} else {
  "-> run skipped" | Tee-Object -FilePath $log -Append
}

"=== VERIFY END ===" | Tee-Object -FilePath $log -Append
Write-Host "Logs: $log"
