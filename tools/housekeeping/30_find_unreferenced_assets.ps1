<# 
kizuki housekeeping: 30_find_unreferenced_assets.ps1
目的:
- pubspec.yaml の assets 宣言と lib/**/*.dart の参照を突き合わせ、
  未参照アセットを検出して JSON レポート化。

使い方:
  .\tools\housekeeping\30_find_unreferenced_assets.ps1
  # => tools/housekeeping/_reports/UNREF_assets_yyyyMMdd_HHmmss/report.json を出力
#>

$ErrorActionPreference = "Stop"
$repo  = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$outDir = Join-Path $PSScriptRoot "_reports\UNREF_assets_$stamp"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null
$reportPath = Join-Path $outDir "report.json"

function Get-PubspecText {
  $p = Join-Path $repo "pubspec.yaml"
  if(-not (Test-Path $p)){ throw "pubspec.yaml not found at $p" }
  return Get-Content $p -Raw -Encoding UTF8
}

function Get-AssetsFromPubspec([string]$yaml){
  $assets = @()
  $lines = $yaml -split "`r?`n"

  $inFlutter = $false
  $inAssets  = $false
  $assetsIndent = 0

  foreach($line in $lines){
    if(-not $inFlutter){
      if($line -match '^\s*flutter:\s*$'){
        $inFlutter = $true
      }
      continue
    }

    if($inFlutter -and -not $inAssets){
      if($line -match '^(\s*)assets:\s*$'){
        $inAssets = $true
        $assetsIndent = $matches[1].Length
        continue
      }
      if($line -match '^\S'){ break }
      continue
    }

    if($inAssets){
      if($line -match '^\s{0,' + $assetsIndent + '}\S' -and $line -notmatch '^\s*#'){
        break
      }
      if($line -match '^\s*-\s*(.+)$'){
        $path = $matches[1].Trim()
        if($path -ne ''){ $assets += $path }
      }
    }
  }
  return $assets
}

function Expand-Assets([string[]]$decls){
  $all = @()
  foreach($d in $decls){
    $d = $d.Replace('/','\')
    $p = Join-Path $repo $d
    if(Test-Path $p){
      if((Get-Item $p).PSIsContainer){
        $files = Get-ChildItem -Path $p -Recurse -File -Force
        foreach($f in $files){
          $rel = $f.FullName.Substring($repo.Path.Length+1).Replace('\','/')
          $all += $rel
        }
      } else {
        $rel = (Resolve-Path $p).Path.Substring($repo.Path.Length+1).Replace('\','/')
        $all += $rel
      }
    } else {
      $all += ("<DECLARED_NOT_FOUND> " + $d.Replace('\','/'))
    }
  }
  return ($all | Select-Object -Unique)
}

function Find-ReferencedAssets {
  $dart = Get-ChildItem -Path (Join-Path $repo "lib") -Recurse -Filter *.dart -File -Force
  $refs = New-Object 'System.Collections.Generic.HashSet[string]'

  $patterns = @(
    'AssetImage\s*\(\s*["'']([^"'']+)["'']',
    'Image\.asset\s*\(\s*["'']([^"'']+)["'']',
    'ExactAssetImage\s*\(\s*["'']([^"'']+)["'']',
    'SvgPicture\.asset\s*\(\s*["'']([^"'']+)["'']',
    '(?:rootBundle|DefaultAssetBundle\.[^)]+)\.(?:loadString|load)\s*\(\s*["'']([^"'']+)["'']'
  )

  foreach($f in $dart){
    $text = Get-Content $f.FullName -Raw -Encoding UTF8
    foreach($pat in $patterns){
      $m = [System.Text.RegularExpressions.Regex]::Matches($text, $pat)
      foreach($x in $m){
        $val = $x.Groups[1].Value.Trim().Replace('\','/')
        if($val){ $refs.Add($val) | Out-Null }
      }
    }
  }

  return $refs
}

$yaml = Get-PubspecText
$decls = Get-AssetsFromPubspec $yaml
$allAssets = Expand-Assets $decls
$refs = Find-ReferencedAssets

$ignoreExt = @('.ttf','.otf')
$actualAssets = $allAssets | Where-Object { $_ -notmatch '^<DECLARED_NOT_FOUND>' } |
  Where-Object { $ignoreExt -notcontains ([IO.Path]::GetExtension($_).ToLower()) }

$unref = @()
foreach($a in $actualAssets){
  if(-not $refs.Contains($a)){
    $unref += $a
  }
}

$report = @{
  repo = $repo.Path.Replace('\','/')
  generated_at = $stamp
  declared_assets = $decls
  expanded_assets = $allAssets
  referenced_assets = @($refs)
  unreferenced_assets = $unref
}

($report | ConvertTo-Json -Depth 8) | Out-File -FilePath $reportPath -Encoding UTF8
Write-Host "Report -> $reportPath"
