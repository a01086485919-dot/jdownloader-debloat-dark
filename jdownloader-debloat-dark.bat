<# : batch launcher (PowerShell ignores this block)
@echo off
setlocal
set "JD_SCRIPT=%~f0"
set "JD_DIR=%~1"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex ([IO.File]::ReadAllText($env:JD_SCRIPT))"
echo.
pause
exit /b
#>

# JDownloader 2: remove ads/premium nags/donate button and enable full dark mode (FlatLaf Dark).
# Usage: double-click, or: jdownloader-debloat-dark.bat "D:\path\to\JDownloader 2"

$ErrorActionPreference = 'Stop'
$jd = if ($env:JD_DIR) { $env:JD_DIR } else { Join-Path $env:LOCALAPPDATA 'JDownloader 2' }
if (-not (Test-Path (Join-Path $jd 'JDownloader2.exe'))) { Write-Host "JDownloader not found in: $jd" -ForegroundColor Red; Write-Host 'Pass the install folder as an argument.'; return }
$cfg = Join-Path $jd 'cfg'
$utf8 = New-Object System.Text.UTF8Encoding($false)

# 1. Close JDownloader (it rewrites its config on exit)
$p = Get-Process JDownloader2 -ErrorAction SilentlyContinue
if ($p) {
    Write-Host 'Closing JDownloader...'
    $p | ForEach-Object { [void]$_.CloseMainWindow() }
    $p | ForEach-Object { [void]$_.WaitForExit(30000) }
    Start-Sleep 2
    Get-Process JDownloader2 -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep 1
}

# 2. Backup
New-Item -ItemType Directory -Force $cfg | Out-Null
$backup = Join-Path $jd ('cfg_backup_' + (Get-Date -Format yyyyMMdd_HHmmss))
Copy-Item $cfg $backup -Recurse
Write-Host "Backup: $backup"

function Set-JdConfig([string]$file, [hashtable]$values) {
    $path = Join-Path $cfg $file
    $obj = if (Test-Path $path) { [IO.File]::ReadAllText($path) | ConvertFrom-Json } else { New-Object psobject }
    if ($null -eq $obj) { $obj = New-Object psobject }
    foreach ($k in $values.Keys) { $obj | Add-Member -NotePropertyName $k -NotePropertyValue $values[$k] -Force }
    New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    [IO.File]::WriteAllText($path, ($obj | ConvertTo-Json -Compress -Depth 20), $utf8)
    Write-Host "Updated $file"
}

# 3. Debloat + dark theme
Set-JdConfig 'org.jdownloader.settings.GraphicalUserInterfaceSettings.json' @{
    lookandfeeltheme                       = 'FLATLAF_DARK'
    bannerenabled                          = $false
    donatebuttonstate                      = 'CUSTOM_HIDDEN'
    donatebuttonlatestautochange           = 4102444800000
    premiumalertspeedcolumnenabled         = $false
    premiumalertetacolumnenabled           = $false
    premiumalerttaskcolumnenabled          = $false
    statusbaraddpremiumbuttonvisible       = $false
    specialdealsenabled                    = $false
    specialdealoboomdialogvisibleonstartup = $false
    updatebuttonflashingenabled            = $false
}
Set-JdConfig 'org.jdownloader.gui.notify.gui.BubbleNotifyConfig.json' @{
    bubblenotifyonupdateavailableenabled = $false
    bubblenotifyonnewreconnectenabled    = $false
}

# 4. Dark colors for JD's own panels/tables (file name = LAF class simple name)
$fg = '#ffdddddd'
Set-JdConfig 'laf\FlatDarkLaf.json' @{
    colorforpanelbackground             = '#ff2b2b2b'
    colorforpanelheaderbackground       = '#ff3c3f41'
    colorforpanelheaderforeground       = $fg
    colorforpanelborders                = '#ff555555'
    colorfortablealternaterowbackground = '#ff313335'
    colorfortablealternaterowforeground = $fg
    colorfortablepackagerowbackground   = '#ff3c3f41'
    colorfortablepackagerowforeground   = '#ffffffff'
    colorfortableselectedrowsbackground = '#ff2f65ca'
    colorfortableselectedrowsforeground = '#ffffffff'
    colorfortablemouseoverrowbackground = '#ff3a3d40'
    colorfortablemouseoverrowforeground = '#ffffffff'
    colorfortablesortedcolumnview       = '#ff333638'
    colorfortablefilteredview           = '#ff3a3520'
    colorfortablerowgap                 = '#ff2b2b2b'
    colorfortooltipforeground           = $fg
    colorforspeedmetertext              = $fg
    colorforspeedmeteraveragetext       = $fg
    configlabelenabledtextcolor         = $fg
    configlabeldisabledtextcolor        = '#ff888888'
    colorforconfigheadertextcolor       = '#ff8ab4f8'
    colorforconfigpaneldescriptiontext  = '#ffaaaaaa'
}

# 5. Restart
Start-Process (Join-Path $jd 'JDownloader2.exe')
Write-Host 'Done. JDownloader restarted (first start may download the FlatLaf theme).' -ForegroundColor Green
Write-Host "To undo: close JDownloader and copy $backup back over $cfg"
