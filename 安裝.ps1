# 朝堂 安裝程式：複製朝堂資料夾到桌面、裝 Claude Code、建桌面捷徑、（可選）每天自動早朝/退朝。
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
  Write-Host '桌面已經有朝堂了。只更新程式檔，不動陛下的帳本、奏摺和官員設定。'
  $update = @('上朝.cmd', '批閱奏摺.cmd', 'CLAUDE.md', 'AGENTS.md',
              '首輔府\奏摺樣板.html', '首輔府\奏摺轉網頁.ps1', '首輔府\自動朝會.ps1',
              '首輔府\自動早朝_指令.md', '首輔府\自動退朝_指令.md', '首輔府\登基.md', '首輔府\皇宮.ico')
  foreach ($f in $update) { Copy-Item (Join-Path $src $f) (Join-Path $court $f) -Force }
  Copy-Item (Join-Path $src '首輔府\朝堂素材') (Join-Path $court '首輔府') -Recurse -Force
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

# 3. Claude Code
Say '3/5 檢查 Claude Code'
$claude = Join-Path $env:USERPROFILE '.local\bin\claude.exe'
if ((Test-Path $claude) -or (Get-Command claude -ErrorAction SilentlyContinue)) { Write-Host '已安裝。' }
elseif (Ask-YesNo '沒有 Claude Code，要現在安裝嗎？（官方安裝指令）') {
  Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression
} else { Write-Host '略過。沒有 Claude Code，上朝按鈕不能用。' }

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
# 奏摺網頁右上「上朝批閱」按鈕用的 chaotang: 網址
$key = 'HKCU:\Software\Classes\chaotang'
New-Item -Path "$key\shell\open\command" -Force | Out-Null
Set-ItemProperty -Path $key -Name '(default)' -Value 'URL:chaotang'
Set-ItemProperty -Path $key -Name 'URL Protocol' -Value ''
Set-ItemProperty -Path "$key\shell\open\command" -Name '(default)' -Value ('"C:\Windows\System32\cmd.exe" /c ""' + (Join-Path $court '批閱奏摺.cmd') + '""')
Write-Host '桌面多了「上朝」和「批閱奏摺」。'

# 5. 每天自動早朝／退朝
Say '5/5 每天自動上朝（可略過）'
Write-Host '自動早朝：每天固定時間，電腦開著就自己寫好奏摺並打開。'
Write-Host '自動退朝：每天晚上自己查今天改了哪些檔案、記進帳本。'
$script = Join-Path $court '首輔府\自動朝會.ps1'
function Register-Court([string]$taskName, [string]$mode, [string]$time) {
  $action  = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -File `"$script`" -Mode $mode"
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
Write-Host '下一步：點桌面的「上朝」。第一次會請陛下登入 Claude 帳號，登入後首輔會問幾個問題完成設定（約 10 分鐘）。'
if (Ask-YesNo '現在就上朝嗎？') { Start-Process (Join-Path $court '上朝.cmd') -WorkingDirectory $court }
