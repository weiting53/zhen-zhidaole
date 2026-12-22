# 移除朝堂的排程、桌面捷徑、chaotang: 網址與加密存放的 API key。不刪桌面的朝堂資料夾（帳本留著）。
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$desktop = [Environment]::GetFolderPath('Desktop')
foreach ($t in @('朝堂-自動早朝', '朝堂-自動退朝')) { Unregister-ScheduledTask -TaskName $t -Confirm:$false -ErrorAction SilentlyContinue }
foreach ($n in @('上朝', '批閱奏摺')) { Remove-Item (Join-Path $desktop "$n.lnk") -ErrorAction SilentlyContinue }
Remove-Item 'HKCU:\Software\Classes\chaotang' -Recurse -ErrorAction SilentlyContinue
Remove-Item (Join-Path $env:LOCALAPPDATA 'chaotang') -Recurse -ErrorAction SilentlyContinue
Write-Host '已移除排程、捷徑、網址與存在本機的 API key。桌面的「朝堂」資料夾沒有刪，不要了可以自己丟進資源回收筒。'
Read-Host '按 Enter 結束'
