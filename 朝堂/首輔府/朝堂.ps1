# Court launcher. Starts the AI tool chosen in 設定.json inside the court folder.
#   -Say 上朝            interactive session that opens with that phrase
#   -Auto morning        headless: write today's memorial, then open it as a web page
#   -Auto evening        headless: check today's progress and update the ledgers
#   -Auto reply          headless: file the decisions sent from the memorial page (奏摺\批閱) into the ledgers
param(
  [string]$Say = '上朝',
  [ValidateSet('', 'morning', 'evening', 'reply')][string]$Auto = '',
  [switch]$NoOpen
)
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$court = Split-Path -Parent $PSScriptRoot
Set-Location $court

# ---- settings ----
$cfg = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot '設定.json') | ConvertFrom-Json
$engine = if ($cfg.engine) { "$($cfg.engine)".ToLower() } else { 'claude' }
$model  = "$($cfg.model)".Trim()
if ($cfg.env) { $cfg.env.PSObject.Properties | ForEach-Object { Set-Item "Env:$($_.Name)" "$($_.Value)" } }

# ---- API keys: encrypted per Windows user by 安裝.ps1, loaded only into this process ----
$keyDir = Join-Path $env:LOCALAPPDATA 'chaotang\keys'
if (Test-Path $keyDir) {
  Get-ChildItem $keyDir -Filter *.dat | ForEach-Object {
    try {
      $sec  = Get-Content $_.FullName | ConvertTo-SecureString
      $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
      Set-Item "Env:$($_.BaseName)" ([Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr))
      [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    } catch { Write-Warning "cannot read key $($_.Name): $_" }
  }
}

function Find-Tool([string]$name) {
  if ($name -eq 'claude') { $p = Join-Path $env:USERPROFILE '.local\bin\claude.exe'; if (Test-Path $p) { return $p } }
  $c = Get-Command $name -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($c) { return $c.Source }
  return $null
}
$tool = Find-Tool $engine
if (-not $tool) { Write-Host "找不到 $engine。請重新執行 安裝.cmd，或檢查 首輔府\設定.json 的 engine。" -ForegroundColor Red; if (-not $Auto) { Read-Host '按 Enter 結束' }; exit 1 }

# ---- dossier: every file the court needs, bundled into one, so the AI reads once instead of a dozen times ----
function New-Dossier {
  $now = Get-Date
  $week = '日一二三四五六'[[int]$now.DayOfWeek]
  $sb = New-Object Text.StringBuilder
  [void]$sb.AppendLine("# 卷宗（啟動程式於 $($now.ToString('yyyy-MM-dd HH:mm')) 自動彙整，對話結束會刪除）")
  [void]$sb.AppendLine('以下已含規章、流程、名冊、在朝官員設定、各府的帳與最近一份奏摺。這些檔案不用再個別讀；要改帳時直接改原檔。')
  [void]$sb.AppendLine('')
  [void]$sb.AppendLine('## 現況（程式查的，不用再查）')
  [void]$sb.AppendLine("- 今天：$($now.ToString('yyyy-MM-dd'))（週$week）")
  try { $c = Get-PSDrive C -ErrorAction Stop; [void]$sb.AppendLine("- C 槽剩餘：$([math]::Round($c.Free / 1GB)) GB") } catch {}
  foreach ($t in @('朝堂-自動早朝', '朝堂-自動退朝')) {
    try { $i = Get-ScheduledTaskInfo -TaskName $t -ErrorAction Stop; [void]$sb.AppendLine("- 排程 $($t)：上次 $($i.LastRunTime.ToString('MM/dd HH:mm'))，結果碼 $($i.LastTaskResult)") } catch {}
  }
  $files = @('朝堂規章.md', '首輔府\朝會流程.md', '首輔府\名冊.json')
  try {
    $roster = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot '名冊.json') | ConvertFrom-Json
    $files += $roster.ministers | Where-Object { $_.active -ne $false -and $_.file } | ForEach-Object { $_.file -replace '/', '\' }
  } catch {}
  $files += @('首輔府\私務帳.md', '首輔府\待問.md', '丞相府\主線帳本.md', '丞相府\資料夾地圖.md', '國師府\修習總綱.md', '將軍府\專案總覽.md', '刺史府\機會雷達.md')
  $last = Get-ChildItem (Join-Path $court '奏摺') -Filter '????-??-??.md' -ErrorAction SilentlyContinue | Sort-Object Name | Select-Object -Last 1
  if ($last) { $files += "奏摺\$($last.Name)" }
  # decisions sent from the memorial page that are not filed yet
  Get-ChildItem (Join-Path $court '奏摺\批閱') -Filter '*.md' -ErrorAction SilentlyContinue | Where-Object { (Get-Content $_.FullName -Raw -Encoding UTF8) -notmatch '已入帳' } | ForEach-Object { $files += "奏摺\批閱\$($_.Name)" }
  foreach ($rel in $files) {
    $p = Join-Path $court $rel
    if (-not (Test-Path $p)) { continue }
    $text = [IO.File]::ReadAllText($p, [Text.Encoding]::UTF8)
    [void]$sb.AppendLine(''); [void]$sb.AppendLine("=====【檔案：$($rel -replace '\\', '/')】=====")
    if ($text.Length -gt 30000) { [void]$sb.AppendLine('（提醒：這個檔超過三萬字，很耗 token。請首輔在奏摺提醒把完成的項目搬到同資料夾的「歸檔.md」。）') }
    [void]$sb.AppendLine($text)
  }
  $out = Join-Path $PSScriptRoot '卷宗.md'
  [IO.File]::WriteAllText($out, $sb.ToString(), (New-Object Text.UTF8Encoding $false))
  $out
}
$dossier = New-Dossier

# ---- interactive ----
if (-not $Auto) {
  $m = @(); if ($model) { $m = @('--model', $model) }
  & $tool @m $Say
  Remove-Item $dossier -ErrorAction SilentlyContinue
  exit $LASTEXITCODE
}
if ($Auto -eq 'morning' -and "$($cfg.morningModel)".Trim()) { $model = "$($cfg.morningModel)".Trim() }
if ($Auto -in @('evening', 'reply') -and "$($cfg.eveningModel)".Trim()) { $model = "$($cfg.eveningModel)".Trim() }

# ---- headless ----
$date   = Get-Date -Format 'yyyy-MM-dd'
$logDir = Join-Path $court '奏摺\log'
New-Item -ItemType Directory -Force $logDir | Out-Null
if ($Auto -eq 'morning')   { $promptFile = '自動早朝_指令.md'; $log = Join-Path $logDir "$date-早朝.log" }
elseif ($Auto -eq 'reply') { $promptFile = '批閱_指令.md';     $log = Join-Path $logDir "$date-批閱.log" }
else                       { $promptFile = '自動退朝_指令.md'; $log = Join-Path $logDir "$date-退朝.log" }
$prompt = (Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot $promptFile)).Replace('{DATE}', $date)
# Read access to Desktop and Documents; write only inside the court folder.
$dirs = @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('MyDocuments')) | Where-Object { $_ -and (Test-Path $_) }

"[$(Get-Date -Format s)] start $Auto ($engine)" | Out-File -FilePath $log -Append -Encoding utf8
if ($engine -eq 'codex') {
  $a = @('exec', '--skip-git-repo-check', '-s', 'workspace-write')
  if ($model) { $a += @('-m', $model) }
  # Empty stdin, otherwise codex waits for a prompt on stdin.
  $null | & $tool @a $prompt 2>&1 | ForEach-Object { "$_" } | Out-File -FilePath $log -Append -Encoding utf8
} else {
  $allowed = @(
    'Read', 'Glob', 'Grep',
    "Edit($court\**)",
    'Bash(ls:*)', 'Bash(stat:*)', 'Bash(find:*)', 'Bash(date:*)', 'Bash(df:*)',
    'Bash(git log:*)', 'Bash(git status:*)',
    'PowerShell(Get-ChildItem:*)', 'PowerShell(Get-Date:*)', 'PowerShell(Get-PSDrive:*)', 'PowerShell(Get-ScheduledTaskInfo:*)'
  )
  if ($Auto -eq 'morning') { $allowed += @('WebSearch', 'WebFetch') }
  $a = @('-p', $prompt)
  if ($model) { $a += @('--model', $model) }
  foreach ($d in $dirs) { $a += @('--add-dir', $d) }
  # Clear parent session vars in case this is launched from inside a Claude Code session.
  Get-ChildItem Env: | Where-Object { $_.Name -like 'CLAUDE*' -and $_.Name -ne 'CLAUDE_CODE_OAUTH_TOKEN' } | ForEach-Object { Remove-Item "Env:$($_.Name)" }
  & $tool @a --allowedTools $allowed 2>&1 | ForEach-Object { "$_" } | Out-File -FilePath $log -Append -Encoding utf8
}
"[$(Get-Date -Format s)] exit $LASTEXITCODE" | Out-File -FilePath $log -Append -Encoding utf8
Remove-Item $dossier -ErrorAction SilentlyContinue

if ($Auto -eq 'morning') {
  $memorial = Join-Path $court "奏摺\$date.md"
  if (Test-Path $memorial) {
    try { & (Join-Path $PSScriptRoot '奏摺轉網頁.ps1') -MdPath $memorial -Open:(-not $NoOpen) | Out-Null }
    catch { if (-not $NoOpen) { Invoke-Item $memorial } }
  } elseif (-not $NoOpen) { Invoke-Item $log }
}
