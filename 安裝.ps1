# 朝堂 安裝程式：複製朝堂資料夾到桌面、選 AI 並接上帳號或 API key、建桌面捷徑、（可選）每天自動早朝/退朝。
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$src     = Join-Path $PSScriptRoot '朝堂'
$desktop = [Environment]::GetFolderPath('Desktop')
$court   = Join-Path $desktop '朝堂'

function Ask-YesNo([string]$q, [bool]$default = $true) {
  $hint = if ($default) { '(Y/n)' } else { '(y/N)' }
  $a = Read-Host "$q $hint"
  if ([string]::IsNullOrWhiteSpace($a)) { return $default }
  return $a.Trim().ToLower().StartsWith('y')
}
function Say([string]$t) { Write-Host ''; Write-Host "== $t" -ForegroundColor Yellow }

Write-Host '朝堂 安裝程式' -ForegroundColor Cyan
Write-Host "朝堂資料夾會放在：$court"

# 1. 複製朝堂資料夾
Say '1/5 複製朝堂資料夾'
if (Test-Path (Join-Path $court '朝堂規章.md')) {
  Write-Host '桌面已經有朝堂了。只更新程式檔，不動你的帳本、奏摺、名冊和官員設定。'
  $update = @('上朝.cmd', '批閱奏摺.cmd', 'CLAUDE.md', 'AGENTS.md',
              '首輔府\奏摺樣板.html', '首輔府\奏摺轉網頁.ps1', '首輔府\朝堂.ps1', '首輔府\批閱接收.ps1', '首輔府\批閱_指令.md',
              '首輔府\自動早朝_指令.md', '首輔府\自動退朝_指令.md', '首輔府\登基.md', '首輔府\皇宮.ico')
  foreach ($f in $update) { Copy-Item (Join-Path $src $f) (Join-Path $court $f) -Force }
  Copy-Item (Join-Path $src '首輔府\朝堂素材') (Join-Path $court '首輔府') -Recurse -Force
  foreach ($f in @('首輔府\名冊.json', '首輔府\設定.json')) { if (-not (Test-Path (Join-Path $court $f))) { Copy-Item (Join-Path $src $f) (Join-Path $court $f) } }
} else {
  Copy-Item $src $desktop -Recurse
}
Write-Host '完成。'

# 2. Git（Claude Code 在 Windows 上需要）
Say '2/5 檢查 Git'
if (Get-Command git -ErrorAction SilentlyContinue) { Write-Host '已安裝。' }
elseif (Ask-YesNo '沒有 Git，要用 winget 安裝嗎？') {
  winget install --id Git.Git -e --source winget --accept-package-agreements --accept-source-agreements
} else { Write-Host '略過。之後若 Claude 說需要 Git，再到 https://git-scm.com 下載。' }

# 3. 選 AI 與接上帳號
Say '3/5 選擇 AI'
Write-Host '朝堂靠一個「能讀資料夾的 AI 工具」運作。請選一種：'
Write-Host '  1) Claude Code，用 Claude 訂閱帳號登入（Pro／Max）  ← 最簡單'
Write-Host '  2) Claude Code，用自己的 Anthropic API key（用多少付多少）'
Write-Host '  3) OpenAI Codex CLI，用 ChatGPT 帳號登入'
Write-Host '  4) OpenAI Codex CLI，用自己的 OpenAI API key'
$choice = Read-Host '輸入 1–4（直接按 Enter = 1）'
if ($choice -notin @('2', '3', '4')) { $choice = '1' }
$engine = if ($choice -in @('3', '4')) { 'codex' } else { 'claude' }

if ($engine -eq 'claude') {
  $claude = Join-Path $env:USERPROFILE '.local\bin\claude.exe'
  if ((Test-Path $claude) -or (Get-Command claude -ErrorAction SilentlyContinue)) { Write-Host 'Claude Code 已安裝。' }
  elseif (Ask-YesNo '沒有 Claude Code，要現在安裝嗎？（官方安裝指令）') { Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression }
  else { Write-Host '略過。沒有 Claude Code，上朝按鈕不能用。' }
} else {
  if (Get-Command codex -ErrorAction SilentlyContinue) { Write-Host 'Codex CLI 已安裝。' }
  elseif (-not (Get-Command npm -ErrorAction SilentlyContinue)) { Write-Host '安裝 Codex CLI 需要 Node.js。請先到 https://nodejs.org 安裝，再重跑一次 安裝.cmd。' -ForegroundColor Red }
  elseif (Ask-YesNo '沒有 Codex CLI，要現在安裝嗎？（npm install -g @openai/codex）') { npm install -g '@openai/codex' }
}

# 寫入設定（只改 engine，其他設定保留）
$cfgPath = Join-Path $court '首輔府\設定.json'
$cfg = Get-Content -Raw -Encoding UTF8 $cfgPath | ConvertFrom-Json
$cfg.engine = $engine
# claude 的模型代號（sonnet／haiku）Codex 不認得，換引擎時清掉，讓它用自己的預設
if ($engine -eq 'codex') { $cfg.morningModel = ''; $cfg.eveningModel = '' }
[IO.File]::WriteAllText($cfgPath, ($cfg | ConvertTo-Json -Depth 5), (New-Object Text.UTF8Encoding $false))

# API key：用 Windows 帳號加密後存在本機，只有朝堂啟動時才載入，不會寫進朝堂資料夾
if ($choice -in @('2', '4')) {
  $var = if ($engine -eq 'codex') { 'OPENAI_API_KEY' } else { 'ANTHROPIC_API_KEY' }
  $sec = Read-Host "請貼上 $var（輸入時畫面不會顯示）" -AsSecureString
  if ($sec.Length -gt 0) {
    $keyDir = Join-Path $env:LOCALAPPDATA 'chaotang\keys'
    New-Item -ItemType Directory -Force $keyDir | Out-Null
    $sec | ConvertFrom-SecureString | Set-Content (Join-Path $keyDir "$var.dat") -Encoding ascii
    Write-Host "已加密存好：$keyDir\$var.dat"
  } else { Write-Host '沒有輸入，略過。之後重跑 安裝.cmd 可以再設定。' }
}

# 4. 桌面捷徑與「上朝批閱」按鈕
Say '4/5 建立桌面捷徑'
$ws  = New-Object -ComObject WScript.Shell
$ico = Join-Path $court '首輔府\皇宮.ico'
foreach ($name in @('上朝', '批閱奏摺')) {
  $lnk = $ws.CreateShortcut((Join-Path $desktop "$name.lnk"))
  $lnk.TargetPath       = Join-Path $court "$name.cmd"
  $lnk.WorkingDirectory = $court
  $lnk.IconLocation     = $ico
  $lnk.Save()
}
# 奏摺網頁的批閱按鈕用 chaotang: 網址把陛下的決定交給 批閱接收.ps1
$key = 'HKCU:\Software\Classes\chaotang'
New-Item -Path "$key\shell\open\command" -Force | Out-Null
Set-ItemProperty -Path $key -Name '(default)' -Value 'URL:chaotang'
Set-ItemProperty -Path $key -Name 'URL Protocol' -Value ''
$ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
Set-ItemProperty -Path "$key\shell\open\command" -Name '(default)' -Value ('"' + $ps + '" -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + (Join-Path $court '首輔府\批閱接收.ps1') + '" "%1"')
Write-Host '桌面多了「上朝」和「批閱奏摺」。'

# 5. 每天自動早朝／退朝
Say '5/5 每天自動上朝（可略過）'
Write-Host '自動早朝：每天固定時間，電腦開著就自己寫好奏摺並打開。'
Write-Host '自動退朝：每天晚上自己查今天改了哪些檔案、記進帳本。'
$script = Join-Path $court '首輔府\朝堂.ps1'
function Register-Court([string]$taskName, [string]$mode, [string]$time) {
  $action  = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -File `"$script`" -Auto $mode"
  $trigger = New-ScheduledTaskTrigger -Daily -At $time
  $set     = New-ScheduledTaskSettingsSet -StartWhenAvailable -DontStopIfGoingOnBatteries -AllowStartIfOnBatteries
  Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $set -Force | Out-Null
  Write-Host "已設定 $taskName：每天 $time"
}
if (Ask-YesNo '要每天自動早朝嗎？') {
  $t = Read-Host '幾點？（直接按 Enter = 08:30）'; if ([string]::IsNullOrWhiteSpace($t)) { $t = '08:30' }
  Register-Court '朝堂-自動早朝' 'morning' $t
}
if (Ask-YesNo '要每天自動退朝（晚上查帳）嗎？' $false) {
  $t = Read-Host '幾點？（直接按 Enter = 23:00）'; if ([string]::IsNullOrWhiteSpace($t)) { $t = '23:00' }
  Register-Court '朝堂-自動退朝' 'evening' $t
}

Write-Host ''
Write-Host '安裝完成！' -ForegroundColor Green
Write-Host '下一步：點桌面的「上朝」。用帳號登入的話，第一次會先請你登入；接著首輔會問幾個問題完成設定（約 10 分鐘）。'
if (Ask-YesNo '現在就上朝嗎？') { Start-Process (Join-Path $court '上朝.cmd') -WorkingDirectory $court }
