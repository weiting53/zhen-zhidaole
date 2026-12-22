# Handler for the chaotang: URL scheme (registered by 安裝.ps1).
#   chaotang:open                              -> open the interactive review session
#   chaotang:reply?t=<token>&d=<date>&p=<b64>  -> decisions made with the buttons on the memorial page
# The URL comes from a browser, so it is untrusted: it is matched against a strict pattern,
# must carry this machine's secret token, and is only ever written to a file as data.
$ErrorActionPreference = 'Stop'
$court = Split-Path -Parent $PSScriptRoot
$raw = (($args | ForEach-Object { "$_" }) -join ' ').Trim().Trim('"')
if ($raw.Length -gt 2100) { exit 1 }

function Show-Note([string]$text) {
  try {
    Add-Type -AssemblyName System.Windows.Forms, System.Drawing
    $n = New-Object System.Windows.Forms.NotifyIcon
    $ico = Join-Path $PSScriptRoot '皇宮.ico'
    $n.Icon = if (Test-Path $ico) { New-Object System.Drawing.Icon $ico } else { [System.Drawing.SystemIcons]::Information }
    $n.Visible = $true
    $n.ShowBalloonTip(5000, '朝堂', $text, [System.Windows.Forms.ToolTipIcon]::None)
    Start-Sleep -Seconds 5
    $n.Dispose()
  } catch {}
}

if ($raw -match '^chaotang:/{0,2}open/?$') {
  Start-Process -FilePath (Join-Path $court '批閱奏摺.cmd') -WorkingDirectory $court
  exit 0
}
if ($raw -notmatch '^chaotang:/{0,2}reply/?\?t=([0-9a-f]{32})&d=(\d{4}-\d{2}-\d{2})&p=([A-Za-z0-9_-]{1,1900})$') { exit 1 }
$token = $Matches[1]; $date = $Matches[2]; $b64 = $Matches[3]

$tokenFile = Join-Path $env:LOCALAPPDATA 'chaotang\token.txt'
if (-not (Test-Path $tokenFile)) { exit 1 }
if ($token -cne (Get-Content $tokenFile -Raw).Trim()) { exit 1 }

$memorial = Join-Path $court "奏摺\$date.md"
if (-not (Test-Path $memorial)) { exit 1 }

# ---- decode and validate the payload ----
$b64 = $b64.Replace('-', '+').Replace('_', '/'); while ($b64.Length % 4) { $b64 += '=' }
$data = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($b64)) | ConvertFrom-Json
function Clean([object]$s, [int]$max) {
  $t = ("$s" -replace '[\r\n\t]+', ' ' -replace '[`|#<>]', '').Trim()
  if ($t.Length -gt $max) { $t = $t.Substring(0, $max) }
  $t
}

# ---- look up the original wording in the memorial ----
function Get-Numbered([string]$headingWord) {
  $items = @{}; $on = $false
  foreach ($line in [IO.File]::ReadAllLines($memorial, [Text.Encoding]::UTF8)) {
    if ($line -match '^##\s') { $on = $line.Contains($headingWord); continue }
    if ($on -and $line -match '^(\d+)\.\s+(.*)$') { $items[[int]$Matches[1]] = $Matches[2].Trim() }
  }
  $items
}
$asks = Get-Numbered '裁示'; $todos = Get-Numbered '三事'

$out = New-Object Text.StringBuilder
[void]$out.AppendLine("## $(Get-Date -Format 'HH:mm') 由奏摺網頁送出（對應 奏摺/$date.md）")
$count = 0
if ($data.a) {
  foreach ($p in $data.a.PSObject.Properties) {
    if ($p.Name -notmatch '^\d{1,2}$') { continue }
    $i = [int]$p.Name; $v = "$($p.Value[0])"; $note = Clean $p.Value[1] 100
    if ($v -notin @('准', '駁', '')) { continue }
    if (-not $asks.ContainsKey($i)) { continue }
    $verdict = if ($v) { $v } else { '（未選准駁）' }
    $line = "- 裁示 $i：**$verdict**｜原奏：$($asks[$i])"
    if ($note) { $line += "｜留言：$note" }
    [void]$out.AppendLine($line); $count++
  }
}
if ($data.d) {
  foreach ($d in $data.d) {
    $i = 0; if (-not [int]::TryParse("$d", [ref]$i)) { continue }
    if (-not $todos.ContainsKey($i)) { continue }
    [void]$out.AppendLine("- 已完成：$($todos[$i])"); $count++
  }
}
$free = Clean $data.n 300
if ($free) { [void]$out.AppendLine("- 其他交代：$free"); $count++ }
if (-not $count) { exit 1 }

$dir = Join-Path $court '奏摺\批閱'
New-Item -ItemType Directory -Force $dir | Out-Null
$file = Join-Path $dir "$date.md"
$enc = New-Object Text.UTF8Encoding $false
if (-not (Test-Path $file)) { [IO.File]::WriteAllText($file, "# 批閱 $date`r`n`r`n", $enc) }
[IO.File]::AppendAllText($file, $out.ToString() + "`r`n", $enc)

# ---- bookkeeping: now (headless AI) or later (next court session picks the file up) ----
$mode = 'now'
try { $cfg = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot '設定.json') | ConvertFrom-Json; if ("$($cfg.replyMode)" -eq 'later') { $mode = 'later' } } catch {}
if ($mode -eq 'later') { Show-Note "批閱已收到（$count 條），下次上朝時入帳。"; exit 0 }
Show-Note "批閱已收到（$count 條），首輔正在記帳。"
& (Join-Path $PSScriptRoot '朝堂.ps1') -Auto reply -NoOpen
if ((Get-Content $file -Raw -Encoding UTF8) -match '已入帳') { Show-Note '帳本已更新。' }
else { Show-Note '記帳沒有完成，下次上朝時會補記。紀錄在 奏摺\log。' }
