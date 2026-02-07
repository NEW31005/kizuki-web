<# 
────────────────────────────────────────────
kizuki housekeeping: 00_scan.ps1
変更点ヘッダー
- プロジェクトの容量実態をスキャンし、CSV/JSONレポートを出力。
- 拡張子別サマリ / ディレクトリ別サマリ / 大容量TOP / Dart依存グラフ を生成。

既知の注意
- ハッシュ計算は重いのでデフォルト無効。必要な時は -HashLarge をつける。
────────────────────────────────────────────
#>

param(
  [switch]$HashLarge = $false,
  [int]$TopN = 200
)

$ErrorActionPreference = "Stop"
$repo = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$outDir = Join-Path $PSScriptRoot "_reports\SCAN_$stamp"
New-Item -ItemType Directory -Path $outDir -Force | Out-Null

Write-Host "Repo: $repo"
Write-Host "Out : $outDir"

# 1) 全ファイル一覧
$files = Get-ChildItem -Path $repo -Recurse -Force `
  | Where-Object { -not $_.PSIsContainer } `
  | Where-Object { $_.FullName -notmatch "\\Z_QUARANTINE_" }

$rows = foreach($f in $files){
  [pscustomobject]@{
    Path    = $f.FullName.Substring($repo.Path.Length+1)
    Size    = $f.Length
    Ext     = [IO.Path]::GetExtension($f.Name).ToLower()
    Modified= $f.LastWriteTimeUtc.ToString("o")
  }
}
$rows | Export-Csv (Join-Path $outDir "files.csv") -NoTypeInformation -Encoding UTF8

# 2) 拡張子サマリ
$extSummary = $rows | Group-Object Ext | ForEach-Object {
  [pscustomobject]@{
    Ext = $_.Name
    Count = $_.Count
    Bytes = ($_.Group | Measure-Object Size -Sum).Sum
  }
} | Sort-Object Bytes -Descending
$extSummary | Export-Csv (Join-Path $outDir "ext_summary.csv") -NoTypeInformation -Encoding UTF8

# 3) ディレクトリサマリ（上位のみ）
$dirSummary = $rows | ForEach-Object {
  $dir = Split-Path $_.Path
  [pscustomobject]@{Dir=$dir; Size=$_.Size}
} | Group-Object Dir | ForEach-Object {
  [pscustomobject]@{
    Dir = $_.Name
    Bytes = ($_.Group | Measure-Object Size -Sum).Sum
    Files = $_.Count
  }
} | Sort-Object Bytes -Descending
$dirSummary | Export-Csv (Join-Path $outDir "dir_summary.csv") -NoTypeInformation -Encoding UTF8

# 4) 大容量ファイル TOPN
$topLarge = $rows | Sort-Object Size -Descending | Select-Object -First $TopN
$topLarge | Export-Csv (Join-Path $outDir "largest_$TopN.csv") -NoTypeInformation -Encoding UTF8

# 5) Dart import グラフ（簡易）
$dartFiles = Get-ChildItem -Path $repo -Recurse -Filter *.dart -Force `
  | Where-Object { $_.FullName -notmatch "\\Z_QUARANTINE_" }
$graph = @{}
foreach($df in $dartFiles){
  $rel = $df.FullName.Substring($repo.Path.Length+1)
  $text = Get-Content $df.FullName -Raw -Encoding UTF8
  $imports = @()
  $matches = Select-String -InputObject $text -Pattern 'import\s+["'']([^"'']+)["'']\s*;' -AllMatches
  foreach($m in $matches.Matches){ $imports += $m.Groups[1].Value }
  $graph[$rel] = $imports
}
($graph | ConvertTo-Json -Depth 6) | Out-File -FilePath (Join-Path $outDir "dart_import_graph.json") -Encoding UTF8

# 6) （任意）重複検出のためのハッシュ
if($HashLarge){
  $candidates = $rows | Where-Object { $_.Size -gt 1048576 } | Sort-Object Size -Descending | Select-Object -First $TopN
  $dup = foreach($c in $candidates){
    $full = Join-Path $repo $c.Path
    try{
      $h = Get-FileHash -Algorithm SHA1 -Path $full
      [pscustomobject]@{Path=$c.Path; Size=$c.Size; SHA1=$h.Hash}
    } catch { }
  }
  $dup | Export-Csv (Join-Path $outDir "hash_top_$TopN.csv") -NoTypeInformation -Encoding UTF8
}

Write-Host "Done. Reports -> $outDir"
