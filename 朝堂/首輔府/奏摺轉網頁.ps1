# Render a memorial .md into a styled .html next to it (no AI, no tokens).
# Names, titles and portraits come from 名冊.json in this folder.
# Usage: powershell -File 奏摺轉網頁.ps1 <path-to-YYYY-MM-DD.md> [-Open]
param(
  [Parameter(Mandatory = $true)][string]$MdPath,
  [switch]$Open
)
function Get-Base64([string]$path) {
  $bytes = [IO.File]::ReadAllBytes((Resolve-Path $path))
  # Strip UTF-8 BOM if present
  if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) { $bytes = $bytes[3..($bytes.Length - 1)] }
  [Convert]::ToBase64String($bytes)
}
$template = Get-Content -Raw -Encoding UTF8 (Join-Path $PSScriptRoot '奏摺樣板.html')
# Secret shared between the page and 批閱接收.ps1, so only pages rendered on this machine can send decisions.
$tokenFile = Join-Path $env:LOCALAPPDATA 'chaotang\token.txt'
if (-not (Test-Path $tokenFile)) {
  New-Item -ItemType Directory -Force (Split-Path $tokenFile) | Out-Null
  [IO.File]::WriteAllText($tokenFile, [guid]::NewGuid().ToString('N'))
}
$token = (Get-Content $tokenFile -Raw).Trim()
$date = [IO.Path]::GetFileNameWithoutExtension($MdPath)
$html = $template.Replace('{{MD_BASE64}}', (Get-Base64 $MdPath)).
                  Replace('{{CONFIG_BASE64}}', (Get-Base64 (Join-Path $PSScriptRoot '名冊.json'))).
                  Replace('{{TOKEN}}', $token).
                  Replace('{{DATE}}', $date)
$out  = [IO.Path]::ChangeExtension((Resolve-Path $MdPath).Path, '.html')
[IO.File]::WriteAllText($out, $html, (New-Object Text.UTF8Encoding $false))
if ($Open) { Invoke-Item $out }
$out
