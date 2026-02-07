<# 
kizuki housekeeping: 32_find_unreferenced_dart.ps1
目的:
- lib/ 配下の Dart 依存グラフを作り、entrypoint（既定: lib/main.dart）から到達しない
  "未参照Dart候補" をレポート化する。隔離は行わない（検出のみ）。

使い方:
  .\tools\housekeeping\32_find_unreferenced_dart.ps1
  # または entrypoint を増やす場合（例: lib/main_dev.dart も起点にする）
  .\tools\housekeeping\32_find_unreferenced_dart.ps1 -Entrypoints @('lib/main.dart','lib/main_dev.dart')

出力:
  tools/housekeeping/_reports/UNREF_dart_yyyyMMdd_HHmmss/report.json
注意:
- 反射・動的ロードは静的解析では検出できないため、結果は"候補"として扱う。
- *.g.dart, *.freezed.dart, *.gen.dart, lib/generated/**, lib/l10n/** などは除外して誤検知を抑制。
#>

[CmdletBinding()]
param(
  [string[]]$Entrypoints = @('lib/main.dart')
)

$ErrorActionPreference = "Stop"
$repo   = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$libDir = Join-Path $repo "lib"

if(-not (Test-Path $libDir)){ throw "lib/ not found at $libDir" }

# 出力ディレクトリ
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$outDir = Join-Path $PSScriptRoot "_reports\UNREF_dart_$stamp"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
$reportPath = Join-Path $outDir "report.json"

# プロジェクト名（package: プリフィクス解決用）
$pubspec = Get-Content (Join-Path $repo "pubspec.yaml") -Raw -Encoding UTF8
$projName = ($pubspec -split "`r?`n" | Where-Object {$_ -match '^\s*name:\s*(.+)$'})
if($projName){
  $projName = $projName[0] -replace '^\s*name:\s*',''
  $projName = $projName.Trim()
}else{
  $projName = ""
}

# 解析対象の Dart ファイル一覧（lib/配下）
$allDart = Get-ChildItem -Path $libDir -Recurse -Filter *.dart -File -Force

# 除外パターン
$ignore = @(
  '\.g\.dart$',
  '\.freezed\.dart$',
  '\.gen\.dart$',
  '\\generated\\',
  '(^|\\)l10n(\\|$)'
)

function Is-Ignored([string]$path){
  foreach($p in $ignore){
    if($path -imatch $p){ return $true }
  }
  return $false
}

# 正規化: 絶対→lib 相対 （lib/foo/bar.dart）
function To-Rel([string]$full){
  return $full.Substring($libDir.Path.Length+1).Replace('\','/')
}

# 依存グラフを構築
$graph = @{}   # rel -> set(imported rel)
foreach($f in $allDart){
  $rel = To-Rel $f.FullName
  $text = Get-Content $f.FullName -Raw -Encoding UTF8

  $imports = New-Object 'System.Collections.Generic.HashSet[string]'

  # import / export / part
  $patterns = @(
    'import\s+["'']([^"'']+)["'']\s*;',
    'export\s+["'']([^"'']+)["'']\s*;',
    'part\s+["'']([^"'']+)["'']\s*;'
  )
  foreach($pat in $patterns){
    $m = [System.Text.RegularExpressions.Regex]::Matches($text, $pat)
    foreach($x in $m){
      $spec = $x.Groups[1].Value.Trim()
      if(!$spec){ continue }

      if($spec.StartsWith('dart:')){ continue }  # SDKはグラフ外
      if($spec.StartsWith('package:')){
        if([string]::IsNullOrEmpty($projName)){ continue }
        # package:kizuki/xxx → lib/xxx に対応付け（他パッケージは無視）
        $prefix = "package:$projName/"
        if($spec.StartsWith($prefix)){
          $relImp = $spec.Substring($prefix.Length)
          $imports.Add($relImp) | Out-Null
        }
      } else {
        # 相対 import/part → 絶対化して lib 相対へ
        $base = Split-Path (Join-Path $libDir $rel.Replace('/','\'))
        $abs  = Resolve-Path (Join-Path $base $spec) -ErrorAction SilentlyContinue
        if($abs){
          $imports.Add((To-Rel $abs.Path)) | Out-Null
        }
      }
    }
  }

  $graph[$rel] = @($imports)
}

# 到達可能集合を計算（DFS）
$reachable = New-Object 'System.Collections.Generic.HashSet[string]'

function Mark-Reachable([string]$start){
  if($reachable.Contains($start)){ return }
  $reachable.Add($start) | Out-Null
  if($graph.ContainsKey($start)){
    foreach($n in $graph[$start]){
      Mark-Reachable $n
    }
  }
}

# 起点を決める
$entryRel = @()
foreach($e in $Entrypoints){
  $abs = Resolve-Path (Join-Path $repo $e) -ErrorAction SilentlyContinue
  if($abs){
    $entryRel += (To-Rel $abs.Path)
  }
}
if($entryRel.Count -eq 0){ throw "Entrypoint not found. Check -Entrypoints." }

foreach($e in $entryRel){ Mark-Reachable $e }

# 候補（未参照）を抽出
$allRel = @()
foreach($f in $allDart){ $allRel += (To-Rel $f.FullName) }

$unref = @()
foreach($r in $allRel){
  if(Is-Ignored($r)){ continue }
  if(-not $reachable.Contains($r)){
    $unref += $r
  }
}

# レポート
$report = @{
  repo = $repo.Path.Replace('\','/')
  generated_at = $stamp
  project_name = $projName
  entrypoints = $entryRel
  reachable = $reachable
  all_lib_dart = $allRel
  unreferenced_dart = $unref
}
($report | ConvertTo-Json -Depth 8) | Out-File -FilePath $reportPath -Encoding UTF8
Write-Host "Report -> $reportPath"
