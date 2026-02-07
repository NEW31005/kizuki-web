<#
kizuki housekeeping: 36_summarize_unreferenced_dart.ps1

目的:
- 32_find_unreferenced_dart.ps1 の report.json を読み、未参照Dartファイルの
  - 総数
  - ディレクトリ別件数（深さ指定）
  - 似た名前のクラスター（stem 単位）
  を要約表示する“観る専用”ツール。ファイル移動は行わない。

使い方:
  .\tools\housekeeping\36_summarize_unreferenced_dart.ps1 -Report "<path-to-report.json>"
  # オプション
  #   -Depth 2             : ディレクトリ集計の深さ (lib 直下を 0 として)
  #   -Top 20              : ランキング表示の上位件数
  #   -NameLike "*question*" : 名前フィルタ（ワイルドカード）
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)]
  [string]$Report,
  [int]$Depth = 2,
  [int]$Top = 20,
  [string]$NameLike = ""
)

$ErrorActionPreference = "Stop"

if(-not (Test-Path $Report)){ throw "Report not found: $Report" }

# 読み込み
$r = Get-Content $Report -Raw -Encoding UTF8 | ConvertFrom-Json
$items = @($r.unreferenced_dart)

# 正規化 & フィルタ
function Norm([string]$p){
  $x = $p.Replace('\','/').TrimStart('/')
  if($x -notmatch '^lib/'){ $x = "lib/$x" }
  return $x
}
$items = $items | ForEach-Object { Norm $_ }
if($NameLike -ne ""){
  $wc = $NameLike
  $items = $items | Where-Object { $_ -like $wc }
}

# 0. 総数
$cnt = $items.Count
Write-Host "=== Unreferenced .dart summary ==="
Write-Host ("Total: {0}" -f $cnt)

if($cnt -eq 0){
  Write-Host "No unreferenced dart files matching the filter."
  return
}

# 1. ディレクトリ別集計（深さ指定）
#    lib/foo/bar/baz.dart, Depth=2 -> key: lib/foo/bar
$groups = @{}
foreach($rel in $items){
  $parts = $rel.Split('/')
  # 最後はファイル名なので除外
  $take = [Math]::Min($Depth + 1, $parts.Length - 1) # +1 は 'lib' を含めるため
  $key = ($parts[0..$take] -join '/')
  if(-not $groups.ContainsKey($key)){ $groups[$key] = 0 }
  $groups[$key] += 1
}
Write-Host ""
Write-Host ("Top dirs (Depth={0})" -f $Depth)
$groups.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First $Top |
  ForEach-Object { "{0,-40}  {1,4}" -f $_.Key, $_.Value } | ForEach-Object { Write-Host $_ }

# 2. “似た名前”クラスター
#    - ファイル名（拡張子除く）を正規化して stem を作る
#    - よくあるサフィックスを剥がす: _model, _models, _screen, _page, _view, _widget,
#      _provider, _service, _repo, _repository, _controller, _state, _logic, _usecase,
#      _adapter, _impl, _helper, _util, _utils, _common, _old, _copy, _bak, _tmp, _test
#    - 末尾の数字や連番も除去
$knownSuffixes = @(
  '_model','_models','_screen','_screens','_page','_pages','_view','_views',
  '_widget','_widgets','_provider','_service','_repo','_repository','_controller',
  '_state','_logic','_usecase','_adapter','_impl','_helper','_util','_utils',
  '_common','_old','_copy','_bak','_tmp','_test'
)

function Get-Stem([string]$fileName){
  $name = [System.IO.Path]::GetFileNameWithoutExtension($fileName).ToLower()
  foreach($s in $knownSuffixes){
    if($name -like "*$s"){ $name = $name.Substring(0, $name.Length - $s.Length) }
  }
  # 末尾の _? と数字を落とす（例: question_2 -> question）
  $name = ($name -replace '(_?\d+)$','')
  # 連続アンダースコア縮約
  $name = ($name -replace '_+','_').Trim('_')
  if([string]::IsNullOrWhiteSpace($name)){ $name = [System.IO.Path]::GetFileNameWithoutExtension($fileName).ToLower() }
  return $name
}

$clusters = @{}
foreach($rel in $items){
  $fn = [System.IO.Path]::GetFileName($rel)
  $stem = Get-Stem $fn
  if(-not $clusters.ContainsKey($stem)){ $clusters[$stem] = @() }
  $clusters[$stem] += $rel
}

# stem サイズが 2 以上のクラスターのみ表示（似た名前の“群れ”）
$multi = $clusters.GetEnumerator() | Where-Object { $_.Value.Count -ge 2 } |
  Sort-Object { $_.Value.Count } -Descending

Write-Host ""
Write-Host "Likely duplicate-name clusters (size >= 2):"
$shown = 0
foreach($kv in $multi){
  if($shown -ge $Top){ break }
  $shown++
  Write-Host ("- {0}  (x{1})" -f $kv.Key, $kv.Value.Count)
  foreach($rel in $kv.Value){
    Write-Host ("    · {0}" -f $rel)
  }
}

# 3. “question”系だけ素早く見たい時のヒント
Write-Host ""
Write-Host "TIP: filter by name"
Write-Host '  e.g. -NameLike "*question*.dart"'
