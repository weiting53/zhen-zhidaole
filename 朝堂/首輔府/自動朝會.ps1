# Auto court: runs Claude Code headless in the court folder.
#   -Mode morning : writes today's memorial and opens it as a web page
#   -Mode evening : checks today's progress and updates the ledgers (no report)
# Registered in Task Scheduler by 安裝.ps1 as "朝堂-自動早朝" / "朝堂-自動退朝".
param([ValidateSet('morning', 'evening')][string]$Mode = 'morning')
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$court  = Split-Path -Parent $PSScriptRoot
$date   = Get-Date -Format 'yyyy-MM-dd'
$logDir = Join-Path $court '奏摺\log'
New-Item -ItemType Directory -Force $logDir | Out-Null

if ($Mode -eq 'morning') { $promptFile = '自動早朝_指令.md'; $log = Join-Path $logDir "$date-早朝.log" }
else                     { $promptFile = '自動退朝_指令.md'; $log = Join-Path $logDir "$date-退朝.log" }
$prompt = (Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot $promptFile)).Replace('{DATE}', $date)

$claude = Join-Path $env:USERPROFILE '.local\bin\claude.exe'
if (-not (Test-Path $claude)) { $claude = (Get-Command claude -ErrorAction SilentlyContinue).Source }
if (-not $claude) { "claude not found" | Out-File $log -Encoding utf8; exit 1 }

# Read access to Desktop and Documents; write only inside the court folder.
$dirs = @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('MyDocuments')) | Where-Object { $_ -and (Test-Path $_) }
$addDir = @(); foreach ($d in $dirs) { $addDir += '--add-dir'; $addDir += $d }

$allowed = @(
  'Read', 'Glob', 'Grep', 'Agent', 'TodoWrite',
  "Edit($court\**)", "Write($court\**)",
  'Bash(ls:*)', 'Bash(stat:*)', 'Bash(find:*)', 'Bash(date:*)', 'Bash(df:*)',
  'Bash(git log:*)', 'Bash(git status:*)',
  'PowerShell(Get-ChildItem:*)', 'PowerShell(Get-Date:*)', 'PowerShell(Get-PSDrive:*)', 'PowerShell(Get-ScheduledTaskInfo:*)'
)
if ($Mode -eq 'morning') { $allowed += @('WebSearch', 'WebFetch') }

Set-Location $court
"[$(Get-Date -Format s)] start $Mode" | Out-File -FilePath $log -Encoding utf8
# Clear parent Claude session vars in case this is launched from inside a Claude Code session.
Get-ChildItem Env: | Where-Object { $_.Name -like 'CLAUDE*' -and $_.Name -ne 'CLAUDE_CODE_OAUTH_TOKEN' } | ForEach-Object { Remove-Item "Env:$($_.Name)" }
& $claude -p $prompt @addDir --allowedTools $allowed 2>&1 |
  ForEach-Object { "$_" } | Out-File -FilePath $log -Append -Encoding utf8
"[$(Get-Date -Format s)] exit $LASTEXITCODE" | Out-File -FilePath $log -Append -Encoding utf8

if ($Mode -eq 'morning') {
  $memorial = Join-Path $court "奏摺\$date.md"
  if (Test-Path $memorial) {
    try { & (Join-Path $PSScriptRoot '奏摺轉網頁.ps1') -MdPath $memorial -Open | Out-Null }
    catch { Invoke-Item $memorial }
  } else { Invoke-Item $log }
}
