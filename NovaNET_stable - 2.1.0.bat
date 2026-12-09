@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title NovaNET V2.1.0

:: Self-elevate to Administrator if not already running elevated
net session >nul 2>&1
if errorlevel 1 (
  echo.
  echo Requesting Administrator privileges for NovaNET ^(Developer: SuperNova^)...
  echo.
  powershell -NoProfile -Command "$q = [char]34; $p = '%~f0'.Replace('''',''''''); $d = '%CD%'.Replace('''',''''''); try { Start-Process -FilePath 'cmd.exe' -ArgumentList ('/d /c call ' + $q + $p + $q) -WorkingDirectory $d -Verb RunAs -ErrorAction Stop } catch { exit 1 }" >nul 2>&1
  if errorlevel 1 (
    echo Failed to elevate to Administrator. Right-click NovaNET.bat and choose "Run as administrator".
    pause >nul
    exit /b 1
  )
  exit /b 0
)

:: Enable ANSI Virtual Terminal Processing
reg query HKCU\Console /v VirtualTerminalLevel >nul 2>&1
if errorlevel 1 reg add HKCU\Console /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul 2>&1

:: Capture ESC character (0x1B) and create fast lightweight sleep helper
for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"
set "SLEEP_VBS=%TEMP%\novanet_sleep_%RANDOM%.vbs"
> "%SLEEP_VBS%" echo If WScript.Arguments.Count ^> 0 Then WScript.Sleep CLng(WScript.Arguments(0))

:: Backup Directory
set "BACKUP_DIR=%USERPROFILE%\NovaNET_Backups"
if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%" >nul 2>&1

:: Advanced Mode State (0 = Hidden, 1 = Unlocked)
set "ADV_UNLOCKED=0"

:: Global Color Palette (Headers slightly brighter than body text)
set "C_PINK=%ESC%[38;2;255;20;147m"
set "C_HEADER=%ESC%[38;2;255;115;205m"
set "C_SUBHDR=%ESC%[38;2;215;145;255m"
set "C_PURPLE=%ESC%[38;2;170;80;245m"
set "C_RED_DARK=%ESC%[38;2;185;25;45m"
set "C_INPUT=%C_RED_DARK%"
set "C_RED_BRIGHT=%ESC%[38;2;255;65;85m"
set "C_GREEN=%ESC%[38;2;75;235;130m"
set "C_YELLOW=%ESC%[38;2;255;215;70m"
set "C_ORANGE=%ESC%[38;2;255;145;45m"
set "C_CYAN=%ESC%[38;2;85;225;255m"
set "C_RESET=%ESC%[0m"
set "C_DARK_GREY=%ESC%[38;2;110;110;110m"

:MENU
cls
echo %C_PINK% ███╗   ██╗ ██████╗ ██╗   ██╗ █████╗ ███╗   ██╗███████╗████████╗%C_RESET%
echo %C_PINK% ████╗  ██║██╔═══██╗██║   ██║██╔══██╗████╗  ██║██╔════╝╚══██╔══╝%C_RESET%
echo %C_PINK% ██╔██╗ ██║██║   ██║██║   ██║███████║██╔██╗ ██║█████╗     ██║   %C_RESET%
echo %C_PINK% ██║╚██╗██║██║   ██║╚██╗ ██╔╝██╔══██║██║╚██╗██║██╔══╝     ██║   %C_RESET%
echo %C_PINK% ██║ ╚████║╚██████╔╝ ╚████╔╝ ██║  ██║██║ ╚████║███████╗   ██║   %C_RESET%
echo %C_PINK% ╚═╝  ╚═══╝ ╚═════╝   ╚═══╝  ╚═╝  ╚═╝╚═╝  ╚═══╝╚══════╝   ╚═╝   %C_RESET%
echo %C_PINK% ---------------- Network Configuration / Diagnostic Toolbox ----------------%C_RESET%
echo.
echo %C_PURPLE% - - - - - - - - - - - - - - Developed by %C_RED_DARK%SuperNova%C_PURPLE% - - - - - - - - - - - - - -%C_RESET%
echo.
echo %C_SUBHDR%----- Standard Options ----- %C_RESET%
echo.
echo %C_SUBHDR%[1] %C_PURPLE%Show IP/MAC Info%C_RESET%
echo %C_SUBHDR%[2] %C_PURPLE%Computer Specifications%C_RESET%
echo %C_SUBHDR%[3] %C_PURPLE%ARP Scanning Module%C_RESET%
echo %C_SUBHDR%[4] %C_PURPLE%Network Troubleshooter ^& Diagnostic%C_RESET%
echo %C_SUBHDR%[5] %C_PURPLE%Network Bandwidth Test%C_RESET%
echo %C_SUBHDR%[6] %C_PURPLE%Live Latency Monitor%C_RESET%
echo.
echo %C_SUBHDR%----- Local AI Tools -----%C_RESET%
echo.
echo %C_SUBHDR%[7] %C_PURPLE%API Latency ^& TTFT Probe%C_RESET%
echo %C_SUBHDR%[8] %C_PURPLE%LAN Link Speed ^& Peer Throughput%C_RESET%
if "%ADV_UNLOCKED%"=="1" (
  echo.
  echo %C_SUBHDR%--- Advanced Options ^(%C_RED_BRIGHT%USE AT YOUR OWN RISK%C_SUBHDR%^) ---%C_RESET%
  echo.
  echo %C_SUBHDR%[9] %C_PURPLE%NovaNET x Windows - Firewall Configuration%C_RESET%
  echo %C_SUBHDR%[A] %C_PURPLE%NovaNET x Windows - Restoration ^& Rollback Sector%C_RESET%
)
echo.
echo %C_SUBHDR%[0] %C_PURPLE%Exit%C_RESET%
echo.
if "%ADV_UNLOCKED%"=="0" (
  <nul set /p "=%C_INPUT%Press a key to select: %ESC%[2B%ESC%[1G%C_DARK_GREY%[i] TIP: Press 'H' to enable advanced mode%C_RESET%%ESC%[2A%ESC%[23G%C_INPUT%"
  choice /c 012345678H /n >nul
  set "MENU_RC=!ERRORLEVEL!"
  <nul set /p "=%C_RESET%%ESC%[2B%ESC%[2K%ESC%[2A"
  if "!MENU_RC!"=="10" goto ADV_PROMPT
  if "!MENU_RC!"=="9" goto LAN_LINKSPEED
  if "!MENU_RC!"=="8" goto AI_LATENCY
  if "!MENU_RC!"=="7" goto LIVE_MONITOR
  if "!MENU_RC!"=="6" goto SPEED_TEST
  if "!MENU_RC!"=="5" goto NET_TROUBLESHOOT
  if "!MENU_RC!"=="4" goto NET_DEVICES
  if "!MENU_RC!"=="3" goto COMP_SPECS
  if "!MENU_RC!"=="2" goto IP_INFO
  if "!MENU_RC!"=="1" goto EXIT_APP
) else (
  <nul set /p "=%C_INPUT%Press a key to select: "
  choice /c 0123456789AH /n >nul
  set "MENU_RC=!ERRORLEVEL!"
  <nul set /p "=%C_RESET%"
  if "!MENU_RC!"=="12" goto ADV_PROMPT
  if "!MENU_RC!"=="11" goto RESTORE_POINTS
  if "!MENU_RC!"=="10" goto PORT_SEARCH
  if "!MENU_RC!"=="9" goto LAN_LINKSPEED
  if "!MENU_RC!"=="8" goto AI_LATENCY
  if "!MENU_RC!"=="7" goto LIVE_MONITOR
  if "!MENU_RC!"=="6" goto SPEED_TEST
  if "!MENU_RC!"=="5" goto NET_TROUBLESHOOT
  if "!MENU_RC!"=="4" goto NET_DEVICES
  if "!MENU_RC!"=="3" goto COMP_SPECS
  if "!MENU_RC!"=="2" goto IP_INFO
  if "!MENU_RC!"=="1" goto EXIT_APP
)
goto MENU

:: ============================================================================
:: STANDARDIZED ERROR OUTPUT HANDLER (FOR SYSTEM / EXECUTION FAILURES)
:: ============================================================================
:SHOW_CMD_ERROR
echo.
cmd /v:off /c "echo %C_RED_BRIGHT%[!] NovaNET failed to execute the command: Unexpected Error%C_RESET%"
echo.
echo %C_PINK%Press any key to return to Main Menu...%C_RESET%
pause >nul
if "!ERR_RETURN_LABEL!"=="" goto MENU
goto !ERR_RETURN_LABEL!

:: ============================================================================
:: HIDDEN ADVANCED MODE VBS WARNING PROMPT
:: ============================================================================
:ADV_PROMPT
set "VBS_FILE=%TEMP%\novanet_adv_%RANDOM%.vbs"
set "VBS_RES=%TEMP%\novanet_adv_res_%RANDOM%.txt"
if exist "%VBS_FILE%" del /f /q "%VBS_FILE%" >nul 2>&1
if exist "%VBS_RES%" del /f /q "%VBS_RES%" >nul 2>&1

> "%VBS_FILE%" echo Set fso = CreateObject("Scripting.FileSystemObject")
>> "%VBS_FILE%" echo msg = "Advanced mode should only be used for intricate diagnostics and by people who are experienced in computer systems. These tools may cause damage to your device if used incorrectly." ^& vbCrLf ^& vbCrLf ^& "SuperNova does not take any responsibility for any damage caused to your device, as it is your full responsibility to use these tools correctly and safely." ^& vbCrLf ^& vbCrLf ^& "It is recommended to create a recovery point using option A after enabling." ^& vbCrLf ^& vbCrLf ^& "Do you want to continue?"
>> "%VBS_FILE%" echo ans = MsgBox(msg, 52, "NovaNET - Advanced Mode Warning")
>> "%VBS_FILE%" echo Set out = fso.CreateTextFile("%VBS_RES%", True)
>> "%VBS_FILE%" echo out.WriteLine ans
>> "%VBS_FILE%" echo out.Close

cscript //NoLogo "%VBS_FILE%" >nul 2>&1
set "VB_ANS="
if exist "%VBS_RES%" for /f "usebackq delims=" %%A in ("%VBS_RES%") do set "VB_ANS=%%A"
if exist "%VBS_FILE%" del /f /q "%VBS_FILE%" >nul 2>&1
if exist "%VBS_RES%" del /f /q "%VBS_RES%" >nul 2>&1

if "%VB_ANS%"=="6" set "ADV_UNLOCKED=1"
goto MENU

:: ============================================================================
:: REUSABLE PERCENTAGE PROGRESS SUBROUTINES (ONLY PERCENTAGE CHANGES COLOR)
:: ============================================================================
:DOT_ANIM
set "ANIM_MSG=%~1"
set "ANIM_CYCLES=%~2"
set "ANIM_MODE=%~3"
if "%ANIM_CYCLES%"=="" set "ANIM_CYCLES=2"
set /a "TOTAL_STEPS=ANIM_CYCLES * 5"
set /a "MAX_PCT=100"
if /I "%ANIM_MODE%"=="no_done" set /a "MAX_PCT=90"
for /L %%i in (0,1,%TOTAL_STEPS%) do (
  set /a "PCT=(%%i * MAX_PCT) / TOTAL_STEPS"
  set "PCT_COL=%C_RED_BRIGHT%"
  if !PCT! GEQ 34 set "PCT_COL=%C_ORANGE%"
  if !PCT! GEQ 91 set "PCT_COL=%C_GREEN%"
  <nul set /p "=%ESC%[2K%ESC%[1G%C_PURPLE%!ANIM_MSG! !PCT_COL![!PCT!%%]%C_RESET%"
  cscript //NoLogo "%SLEEP_VBS%" 65 >nul 2>&1
)
if /I "%ANIM_MODE%"=="no_done" exit /b 0
<nul set /p "=%ESC%[2K%ESC%[1G%C_PURPLE%!ANIM_MSG! %C_GREEN%[100%%]%C_RESET%"
echo.
echo.
exit /b 0

:DOT_ANIM_FINISH
<nul set /p "=%ESC%[2K%ESC%[1G%C_PURPLE%!ANIM_MSG! %C_GREEN%[100%%]%C_RESET%"
echo.
echo.
exit /b 0

:DOT_ANIM_FAIL
<nul set /p "=%ESC%[2K%ESC%[1G%C_PURPLE%!ANIM_MSG! %C_RED_BRIGHT%[FAILED]%C_RESET%"
echo.
echo.
exit /b 0

:: ============================================================================
:: REUSABLE SNAPSHOT SUBROUTINE (RETURNS 0 ON SUCCESS, 1 ON FAILURE)
:: ============================================================================
:CREATE_SNAPSHOT
set "SNAP_LABEL=%~1"
if "!SNAP_LABEL!"=="" set "SNAP_LABEL=Manual Snapshot"
set "NOVANET_SNAP_LABEL=!SNAP_LABEL!"
set "NOVANET_BACKUP_DIR=%BACKUP_DIR%"
set "PS_SNAP=%TEMP%\novanet_snap_%RANDOM%.ps1"
if exist "%PS_SNAP%" del /f /q "%PS_SNAP%" >nul 2>&1

> "%PS_SNAP%" echo $ErrorActionPreference = 'Stop'
>> "%PS_SNAP%" echo $dir = $env:NOVANET_BACKUP_DIR
>> "%PS_SNAP%" echo $lbl = $env:NOVANET_SNAP_LABEL
>> "%PS_SNAP%" echo if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force ^| Out-Null }
>> "%PS_SNAP%" echo $ts = Get-Date -Format 'yyyyMMdd_HHmmss'
>> "%PS_SNAP%" echo $snapName = 'RP_' + $ts
>> "%PS_SNAP%" echo $snapPath = Join-Path -Path $dir -ChildPath $snapName
>> "%PS_SNAP%" echo New-Item -ItemType Directory -Path $snapPath -Force ^| Out-Null
>> "%PS_SNAP%" echo $meta = [PSCustomObject]@{ Timestamp = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); Label = $lbl; Folder = $snapName }
>> "%PS_SNAP%" echo $meta ^| ConvertTo-Json ^| Out-File -FilePath (Join-Path -Path $snapPath -ChildPath 'meta.json') -Encoding UTF8
>> "%PS_SNAP%" echo ipconfig /all ^| Out-File -FilePath (Join-Path -Path $snapPath -ChildPath 'ipconfig_report.txt') -Encoding UTF8
>> "%PS_SNAP%" echo $fwPath = Join-Path -Path $snapPath -ChildPath 'firewall.wfw'
>> "%PS_SNAP%" echo netsh advfirewall export "$fwPath" ^| Out-Null
>> "%PS_SNAP%" echo if ($LASTEXITCODE -ne 0) { exit 1 }
>> "%PS_SNAP%" echo $adapters = @(Get-NetAdapter -ErrorAction SilentlyContinue ^| Where-Object { $_.InterfaceDescription -notlike '*Loopback*' })
>> "%PS_SNAP%" echo $state = foreach ($a in $adapters) {
>> "%PS_SNAP%" echo   $ipInterface = Get-NetIPInterface -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue
>> "%PS_SNAP%" echo   $ips = @(Get-NetIPAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue ^| Where-Object { $_.IPAddress -notlike '169.254.*' })
>> "%PS_SNAP%" echo   $gw = (Get-NetRoute -InterfaceIndex $a.ifIndex -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Select-Object -First 1).NextHop
>> "%PS_SNAP%" echo   $dns = @(Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses
>> "%PS_SNAP%" echo   $dhcpVal = if ($ipInterface) { $ipInterface.Dhcp.ToString() } else { 'Enabled' }
>> "%PS_SNAP%" echo   [PSCustomObject]@{ Name = $a.Name; Dhcp = $dhcpVal; IPs = @($ips ^| ForEach-Object { @{ IPAddress = $_.IPAddress; PrefixLength = $_.PrefixLength } }); Gateway = $gw; DnsServers = @($dns) }
>> "%PS_SNAP%" echo }
>> "%PS_SNAP%" echo $state ^| ConvertTo-Json -Depth 5 ^| Out-File -FilePath (Join-Path -Path $snapPath -ChildPath 'network_state.json') -Encoding UTF8

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SNAP%" >nul 2>&1
set "SNAP_RC=%ERRORLEVEL%"
if exist "%PS_SNAP%" del /f /q "%PS_SNAP%" >nul 2>&1
set "NOVANET_SNAP_LABEL="
set "NOVANET_BACKUP_DIR="
exit /b %SNAP_RC%

:: ============================================================================
:: [1] SHOW IP INFO
:: ============================================================================
:IP_INFO
cls
echo %C_HEADER%=== [1] NETWORK ADAPTER ADDRESS VIEW ===%C_RESET%
echo.
call :DOT_ANIM "Reading network interfaces" 2
echo %C_SUBHDR%--- Interfaces on %COMPUTERNAME% ---%C_RESET%
echo.
set "PS_IP=%TEMP%\novanet_ip_%RANDOM%.ps1"
> "%PS_IP%" echo $cSub = '%C_SUBHDR%'; $cBody = '%C_PURPLE%'; $cRst = '%C_RESET%'
>> "%PS_IP%" echo $adapters = Get-NetAdapter -ErrorAction SilentlyContinue ^| Where-Object { $_.InterfaceDescription -notlike '*Loopback*' }
>> "%PS_IP%" echo foreach ($a in $adapters) {
>> "%PS_IP%" echo   $ipObjs = @(Get-NetIPAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue)
>> "%PS_IP%" echo   $gwObj = Get-NetRoute -InterfaceIndex $a.ifIndex -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Sort-Object RouteMetric ^| Select-Object -First 1
>> "%PS_IP%" echo   $dnsList = (Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses
>> "%PS_IP%" echo   $ipStr = if ($ipObjs.Count -gt 0) { ($ipObjs ^| ForEach-Object { $_.IPAddress + '/' + $_.PrefixLength }) -join ', ' } else { 'None' }
>> "%PS_IP%" echo   $gwStr = if ($gwObj) { $gwObj.NextHop } else { 'None' }
>> "%PS_IP%" echo   $dnsStr = if ($dnsList) { $dnsList -join ', ' } else { 'None' }
>> "%PS_IP%" echo   Write-Host ($cSub + '[' + $a.Name + ']' + $cBody + '  MAC: ' + $a.MacAddress + $cRst)
>> "%PS_IP%" echo   Write-Host ($cBody + '   IPv4: ' + $ipStr + '   Gateway: ' + $gwStr + '   DNS: ' + $dnsStr + $cRst)
>> "%PS_IP%" echo   Write-Host ''
>> "%PS_IP%" echo }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_IP%"
if exist "%PS_IP%" del /f /q "%PS_IP%" >nul 2>&1

echo %C_SUBHDR%--- Options ---%C_RESET%
echo.
echo %C_PURPLE%[M] More Info (Full ipconfig /all)%C_RESET%
echo %C_PINK%[B] Back to main menu%C_RESET%
echo.
<nul set /p "=%C_INPUT%Press [M] or [B]: "
choice /c MB /n >nul
set "IP_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%IP_RC%"=="2" goto MENU
goto IP_INFO_ALL

:IP_INFO_ALL
cls
echo %C_HEADER%=== [1] FULL IP CONFIGURATION (IPCONFIG /ALL) ===%C_RESET%
echo.
<nul set /p "=%C_PURPLE%"
ipconfig /all
<nul set /p "=%C_RESET%"
echo.
echo %C_PINK%Press any key to return to Main Menu...%C_RESET%
pause >nul
goto MENU

:: ============================================================================
:: [2] COMPUTER SPECIFICATIONS
:: ============================================================================
:COMP_SPECS
cls
echo %C_HEADER%=== [2] COMPUTER SPECIFICATIONS ^& STORAGE ===%C_RESET%
echo.
call :DOT_ANIM "Querying hardware, active GPU, sensors, and drives" 2
set "PS_HW=%TEMP%\novanet_hw_%RANDOM%.ps1"
> "%PS_HW%" echo $cSub = '%C_SUBHDR%'; $cBody = '%C_PURPLE%'; $cRst = '%C_RESET%'
>> "%PS_HW%" echo Write-Host ($cSub + '--- Hardware Overview ---' + $cRst)
>> "%PS_HW%" echo Write-Host ''
>> "%PS_HW%" echo $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
>> "%PS_HW%" echo $cpu = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue ^| Select-Object -First 1
>> "%PS_HW%" echo $cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
>> "%PS_HW%" echo $mb = Get-CimInstance Win32_BaseBoard -ErrorAction SilentlyContinue ^| Select-Object -First 1
>> "%PS_HW%" echo $mbDisplay = if ($mb -and $mb.Product) { $mb.Product.Trim() } elseif ($cs -and $cs.Model) { $cs.Model.Trim() } else { 'Unknown' }
>> "%PS_HW%" echo $ramGB = if ($cs -and $cs.TotalPhysicalMemory) { [math]::Round($cs.TotalPhysicalMemory / 1GB, 2) } else { 0 }
>> "%PS_HW%" echo $gpus = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue ^| Where-Object { $_.Name -and $_.Name -notmatch 'Meta Virtual^|Microsoft Basic^|Microsoft Remote^|Parsec^|VirtualBox^|VMware^|Citrix^|TeamViewer^|AnyDesk^|Spacedesk^|Iriun^|OBS Virtual' })
>> "%PS_HW%" echo $activeGpu = $gpus ^| Where-Object { $_.VideoModeDescription -and [int64]$_.AdapterRAM -gt 0 } ^| Sort-Object { [int64]$_.AdapterRAM } -Descending ^| Select-Object -First 1
>> "%PS_HW%" echo if (-not $activeGpu) { $activeGpu = $gpus ^| Sort-Object { [int64]$_.AdapterRAM } -Descending ^| Select-Object -First 1 }
>> "%PS_HW%" echo if (-not $activeGpu) { $activeGpu = Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue ^| Select-Object -First 1 }
>> "%PS_HW%" echo $gpuDisplay = if ($activeGpu) { $activeGpu.Name } else { 'Unknown GPU' }
>> "%PS_HW%" echo $vramBytes = 0
>> "%PS_HW%" echo if ($activeGpu) {
>> "%PS_HW%" echo   $regKeys = Get-ItemProperty -Path 'HKLM:\SYSTEM\ControlSet001\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0*' -ErrorAction SilentlyContinue
>> "%PS_HW%" echo   $regMatch = $regKeys ^| Where-Object { $_.DriverDesc -eq $activeGpu.Name -and $_.'HardwareInformation.qwMemorySize' } ^| Select-Object -First 1
>> "%PS_HW%" echo   if (-not $regMatch -and $activeGpu.PNPDeviceID) { $regMatch = $regKeys ^| Where-Object { $_.MatchingDeviceId -and ($activeGpu.PNPDeviceID -like ($_.MatchingDeviceId + '*')) -and $_.'HardwareInformation.qwMemorySize' } ^| Select-Object -First 1 }
>> "%PS_HW%" echo   if ($regMatch) { $vramBytes = [int64]$regMatch.'HardwareInformation.qwMemorySize' }
>> "%PS_HW%" echo   elseif ([int64]$activeGpu.AdapterRAM -gt 0) { $vramBytes = [int64]$activeGpu.AdapterRAM }
>> "%PS_HW%" echo }
>> "%PS_HW%" echo if ($vramBytes -gt 0) { $vramGB = [math]::Round($vramBytes / 1GB, 0); if ($vramGB -lt 1) { $vramGB = [math]::Round($vramBytes / 1GB, 1) }; $gpuDisplay = $gpuDisplay + ' (' + $vramGB + ' GB)' }
>> "%PS_HW%" echo Write-Host ($cSub + 'PC Name     : ' + $cBody + $env:COMPUTERNAME + $cRst)
>> "%PS_HW%" echo Write-Host ($cSub + 'Motherboard : ' + $cBody + $mbDisplay + $cRst)
>> "%PS_HW%" echo Write-Host ($cSub + 'CPU         : ' + $cBody + $cpu.Name + $cRst)
>> "%PS_HW%" echo Write-Host ($cSub + 'RAM         : ' + $cBody + $ramGB + ' GB' + $cRst)
>> "%PS_HW%" echo Write-Host ($cSub + 'GPU         : ' + $cBody + $gpuDisplay + $cRst)
>> "%PS_HW%" echo Write-Host ($cSub + 'OS          : ' + $cBody + $os.Caption + ' (' + $os.OSArchitecture + ')' + $cRst)
>> "%PS_HW%" echo Write-Host ''
>> "%PS_HW%" echo Write-Host ($cSub + '--- Temperatures (If Exposed by Sensors/WMI) ---' + $cRst)
>> "%PS_HW%" echo Write-Host ''
>> "%PS_HW%" echo $temps = Get-CimInstance -Namespace root/wmi -ClassName MSAcpi_ThermalZoneTemperature -ErrorAction SilentlyContinue
>> "%PS_HW%" echo if ($temps) { foreach ($t in $temps) { $c = [math]::Round(($t.CurrentTemperature / 10) - 273.15, 1); Write-Host ($cSub + $t.InstanceName + ' : ' + $cBody + $c + ' C' + $cRst) } } else { Write-Host ($cBody + 'ACPI thermal sensors not exposed via WMI (run as Admin or use LibreHardwareMonitor/HWiNFO)' + $cRst) }
>> "%PS_HW%" echo Write-Host ''
>> "%PS_HW%" echo Write-Host ($cSub + '--- Storage Drives ^& Available Space ---' + $cRst)
>> "%PS_HW%" echo Write-Host ''
>> "%PS_HW%" echo $disks = Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3 OR DriveType=2' -ErrorAction SilentlyContinue
>> "%PS_HW%" echo foreach ($d in $disks) {
>> "%PS_HW%" echo   if ($d.Size -gt 0) {
>> "%PS_HW%" echo     $freePct = ($d.FreeSpace / $d.Size); $barLen = 20; $filled = [math]::Round($freePct * $barLen); $empty = $barLen - $filled
>> "%PS_HW%" echo     $bar = ('#' * $empty) + ('-' * $filled); $freeGB = [math]::Round($d.FreeSpace / 1GB, 1); $totGB = [math]::Round($d.Size / 1GB, 1); $pctInt = [math]::Round($freePct * 100)
>> "%PS_HW%" echo     Write-Host ($cSub + 'Drive ' + $d.DeviceID + ' : ' + $cBody + '[' + $bar + '] ' + $freeGB + ' GB / ' + $totGB + ' GB free (' + $pctInt + '%%)' + $cRst)
>> "%PS_HW%" echo   }
>> "%PS_HW%" echo }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_HW%"
if exist "%PS_HW%" del /f /q "%PS_HW%" >nul 2>&1

echo.
echo %C_PINK%Press any key to return to Main Menu...%C_RESET%
pause >nul
goto MENU

:: ============================================================================
:: [3] SHOW DEVICES ON NETWORK
:: ============================================================================
:NET_DEVICES
cls
echo %C_HEADER%=== [3] DEVICES ON LOCAL NETWORK (ARP SCAN) ===%C_RESET%
echo.
call :DOT_ANIM "Reading ARP table" 1
echo %C_SUBHDR%--- ARP Table Entries ---%C_RESET%
echo.
set "PS_ARP=%TEMP%\novanet_arp_%RANDOM%.ps1"
> "%PS_ARP%" echo $cBody = '%C_PURPLE%'; $cGrn = '%C_GREEN%'; $cRed = '%C_RED_BRIGHT%'; $cSub = '%C_SUBHDR%'; $cRst = '%C_RESET%'
>> "%PS_ARP%" echo $raw = arp -a
>> "%PS_ARP%" echo $rows = foreach ($line in $raw) {
>> "%PS_ARP%" echo   if ($line.Trim() -match '^(\d+\.\d+\.\d+\.\d+)\s+([0-9a-fA-F-]{17})\s+(\S+)') {
>> "%PS_ARP%" echo     $ip = $matches[1]; $mac = $matches[2].ToUpper(); $kind = $matches[3].ToLower()
>> "%PS_ARP%" echo     if ($kind -eq 'static') { continue }
>> "%PS_ARP%" echo     $resolved = $false; $hostName = 'Unknown'
>> "%PS_ARP%" echo     try { $task = [System.Net.Dns]::GetHostEntryAsync($ip); if ($task.Wait(70) -and $task.Result.HostName) { $hostName = $task.Result.HostName; $resolved = $true } } catch {}
>> "%PS_ARP%" echo     $oct = $ip.Split('.') ^| ForEach-Object { ([int]$_).ToString('000') }
>> "%PS_ARP%" echo     [PSCustomObject]@{ SortKey = ($oct -join '.'); IPAddress = $ip; MAC = $mac; Type = $kind; Hostname = $hostName; Resolved = $resolved }
>> "%PS_ARP%" echo   }
>> "%PS_ARP%" echo }
>> "%PS_ARP%" echo if (-not $rows -or @($rows).Count -eq 0) { Write-Host ($cBody + 'No non-static IPv4 ARP entries found' + $cRst) } else {
>> "%PS_ARP%" echo   Write-Host ($cSub + ('{0,-16} {1,-19} {2,-10} {3}' -f 'IPAddress','MAC','Type','Hostname') + $cRst)
>> "%PS_ARP%" echo   foreach ($r in ($rows ^| Sort-Object SortKey)) {
>> "%PS_ARP%" echo     $hCol = if ($r.Resolved) { $cGrn } else { $cRed }
>> "%PS_ARP%" echo     Write-Host ($cBody + ('{0,-16} {1,-19} {2,-10} ' -f $r.IPAddress, $r.MAC, $r.Type) + $hCol + $r.Hostname + $cRst)
>> "%PS_ARP%" echo   }
>> "%PS_ARP%" echo }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_ARP%"
if exist "%PS_ARP%" del /f /q "%PS_ARP%" >nul 2>&1

echo.
echo %C_PINK%Press any key to return to Main Menu...%C_RESET%
pause >nul
goto MENU

:: ============================================================================
:: [4] NETWORK TROUBLESHOOTER
:: ============================================================================
:NET_TROUBLESHOOT
cls
echo %C_HEADER%=== [4] NETWORK TROUBLESHOOTING ^& DIAGNOSTIC ===%C_RESET%
echo.
call :DOT_ANIM "Inspecting adapters, IP leases, gateways, and DNS" 2
set "PS_M5=%TEMP%\novanet_m5_%RANDOM%.ps1"
> "%PS_M5%" echo $cSub = '%C_SUBHDR%'; $cBody = '%C_PURPLE%'; $cCrit = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cOk = '%C_GREEN%'; $cNonCrit = '%C_ORANGE%'; $cRst = '%C_RESET%'
>> "%PS_M5%" echo $bang = [string][char]33; $tagCrit = '[' + $bang + ']'
>> "%PS_M5%" echo $critical = New-Object System.Collections.Generic.List[string]
>> "%PS_M5%" echo $nonCrit = New-Object System.Collections.Generic.List[string]
>> "%PS_M5%" echo $hasAnyConnection = $false
>> "%PS_M5%" echo $adapters = @(Get-NetAdapter -ErrorAction SilentlyContinue ^| Where-Object { $_.InterfaceDescription -notlike '*Loopback*' })
>> "%PS_M5%" echo Write-Host ($cSub + '--- Adapter ^& IPv4 Audit ---' + $cRst); Write-Host ''
>> "%PS_M5%" echo if ($adapters.Count -eq 0) {
>> "%PS_M5%" echo   Write-Host ($cNonCrit + '[?] No network adapters detected on this system' + $cRst); Write-Host ''
>> "%PS_M5%" echo   $nonCrit.Add('No non-loopback network adapters were detected')
>> "%PS_M5%" echo } else {
>> "%PS_M5%" echo   foreach ($a in $adapters) {
>> "%PS_M5%" echo     $ips = @(Get-NetIPAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue)
>> "%PS_M5%" echo     $gw = (Get-NetRoute -InterfaceIndex $a.ifIndex -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Select-Object -First 1).NextHop
>> "%PS_M5%" echo     $dns = (Get-DnsClientServerAddress -InterfaceIndex $a.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue).ServerAddresses -join ', '
>> "%PS_M5%" echo     if (-not $dns) { $dns = 'None' }; if (-not $gw) { $gw = 'None' }
>> "%PS_M5%" echo     $isEmpty = ($a.Status -match 'Not Present')
>> "%PS_M5%" echo     $isDisc = ($a.Status -match 'Disconnected^|Disabled')
>> "%PS_M5%" echo     if ($isEmpty) {
>> "%PS_M5%" echo       $nonCrit.Add('Adapter [' + $a.Name + '] is an empty adapter (' + $a.Status + ')')
>> "%PS_M5%" echo       Write-Host ($cSub + 'Adapter : ' + $cBody + $a.Name + ' [' + $a.Status + '] -^> Empty adapter' + $cRst)
>> "%PS_M5%" echo       Write-Host ($cSub + '  IPv4  : ' + $cBody + 'None' + $cSub + ' ^| Gateway: ' + $cBody + $gw + $cSub + ' ^| DNS: ' + $cBody + $dns + $cRst)
>> "%PS_M5%" echo       Write-Host ''
>> "%PS_M5%" echo     } elseif ($isDisc) {
>> "%PS_M5%" echo       $nonCrit.Add('Adapter [' + $a.Name + '] is ' + $a.Status + ' (inactive adapter)')
>> "%PS_M5%" echo       $ipDisplay = if ($ips.Count -gt 0) { ($ips[0].IPAddress + '/' + $ips[0].PrefixLength) } else { 'None' }
>> "%PS_M5%" echo       Write-Host ($cSub + 'Adapter : ' + $cBody + $a.Name + ' [' + $a.Status + ']' + $cRst)
>> "%PS_M5%" echo       Write-Host ($cSub + '  IPv4  : ' + $cBody + $ipDisplay + ' -^> ' + $a.Status + $cRst)
>> "%PS_M5%" echo       Write-Host ($cSub + '  Gateway: ' + $cBody + $gw + $cSub + ' ^| DNS: ' + $cBody + $dns + $cRst)
>> "%PS_M5%" echo       Write-Host ''
>> "%PS_M5%" echo     } elseif ($ips.Count -gt 0) {
>> "%PS_M5%" echo       foreach ($ip in $ips) {
>> "%PS_M5%" echo         $flag = 'OK'
>> "%PS_M5%" echo         if ($ip.IPAddress -like '169.254.*') {
>> "%PS_M5%" echo           $flag = 'CRITICAL (APIPA 169.254.x.x - DHCP lease failed)'
>> "%PS_M5%" echo           $critical.Add('[' + $a.Name + '] has APIPA address ' + $ip.IPAddress + ' (no DHCP lease or cable/link issue)')
>> "%PS_M5%" echo         } elseif ($a.Status -eq 'Up' -and $gw -eq 'None') {
>> "%PS_M5%" echo           $flag = 'CRITICAL (Active adapter has no Default Gateway)'
>> "%PS_M5%" echo           $critical.Add('[' + $a.Name + '] is Up with IP ' + $ip.IPAddress + ' but has no Default Gateway')
>> "%PS_M5%" echo         } elseif ($a.Status -eq 'Up') {
>> "%PS_M5%" echo           $hasAnyConnection = $true
>> "%PS_M5%" echo         }
>> "%PS_M5%" echo         Write-Host ($cSub + 'Adapter : ' + $cBody + $a.Name + ' [' + $a.Status + ']' + $cRst)
>> "%PS_M5%" echo         Write-Host ($cSub + '  IPv4  : ' + $cBody + $ip.IPAddress + '/' + $ip.PrefixLength + ' -^> ' + $flag + $cRst)
>> "%PS_M5%" echo         Write-Host ($cSub + '  Gateway: ' + $cBody + $gw + $cSub + ' ^| DNS: ' + $cBody + $dns + $cRst)
>> "%PS_M5%" echo         Write-Host ''
>> "%PS_M5%" echo       }
>> "%PS_M5%" echo     } elseif ($a.Status -eq 'Up') {
>> "%PS_M5%" echo       $critical.Add('[' + $a.Name + '] is Up without an IPv4 address')
>> "%PS_M5%" echo       Write-Host ($cSub + 'Adapter : ' + $cBody + $a.Name + ' [' + $a.Status + '] -^> CRITICAL (No IPv4 address)' + $cRst)
>> "%PS_M5%" echo       Write-Host ($cSub + '  IPv4  : ' + $cBody + 'None' + $cSub + ' ^| Gateway: ' + $cBody + $gw + $cSub + ' ^| DNS: ' + $cBody + $dns + $cRst)
>> "%PS_M5%" echo       Write-Host ''
>> "%PS_M5%" echo     } else {
>> "%PS_M5%" echo       $nonCrit.Add('Adapter [' + $a.Name + '] is an empty or inactive adapter (' + $a.Status + ')')
>> "%PS_M5%" echo       Write-Host ($cSub + 'Adapter : ' + $cBody + $a.Name + ' [' + $a.Status + '] -^> Empty adapter' + $cRst)
>> "%PS_M5%" echo       Write-Host ($cSub + '  IPv4  : ' + $cBody + 'None' + $cSub + ' ^| Gateway: ' + $cBody + $gw + $cSub + ' ^| DNS: ' + $cBody + $dns + $cRst)
>> "%PS_M5%" echo       Write-Host ''
>> "%PS_M5%" echo     }
>> "%PS_M5%" echo   }
>> "%PS_M5%" echo }
>> "%PS_M5%" echo Write-Host ($cSub + '--- Connectivity ^& DNS Checks ---' + $cRst); Write-Host ''
>> "%PS_M5%" echo $primaryGw = (Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Sort-Object RouteMetric ^| Select-Object -First 1).NextHop
>> "%PS_M5%" echo if ($primaryGw) {
>> "%PS_M5%" echo   $gwPing = Test-Connection -ComputerName $primaryGw -Count 1 -Quiet -ErrorAction SilentlyContinue
>> "%PS_M5%" echo   if ($gwPing) { $hasAnyConnection = $true; Write-Host ($cBody + 'Default Gateway (' + $primaryGw + ') Reachable : ' + $cOk + 'YES' + $cRst) }
>> "%PS_M5%" echo   else { Write-Host ($cBody + 'Default Gateway (' + $primaryGw + ') Reachable : ' + $cCrit + 'NO' + $cRst); $critical.Add('Default gateway ' + $primaryGw + ' did not respond to ping') }
>> "%PS_M5%" echo } else {
>> "%PS_M5%" echo   Write-Host ($cBody + 'Default Gateway Reachable : ' + $cCrit + 'NONE (No 0.0.0.0/0 route)' + $cRst)
>> "%PS_M5%" echo   $nonCrit.Add('No default gateway route (0.0.0.0/0) is currently active')
>> "%PS_M5%" echo }
>> "%PS_M5%" echo $dnsOk = $false; try { $null = [System.Net.Dns]::GetHostAddresses('dns.google'); $dnsOk = $true; $hasAnyConnection = $true } catch {}
>> "%PS_M5%" echo if ($dnsOk) { Write-Host ($cBody + 'DNS Resolution (dns.google) : ' + $cOk + 'OK' + $cRst) }
>> "%PS_M5%" echo else { Write-Host ($cBody + 'DNS Resolution (dns.google) : ' + $cCrit + 'FAILED' + $cRst); $critical.Add('DNS name resolution failed - check DNS server settings or upstream connectivity') }
>> "%PS_M5%" echo Write-Host ''; Write-Host ($cSub + '--- Diagnostic Summary ---' + $cRst); Write-Host ''
>> "%PS_M5%" echo if (-not $hasAnyConnection) {
>> "%PS_M5%" echo   1..6 ^| ForEach-Object {
>> "%PS_M5%" echo     $col = if (($_ %% 2) -eq 1) { $cCrit } else { $cYel }
>> "%PS_M5%" echo     [Console]::Write("`r" + $col + '[X_X] FATAL ERROR: NO CONNECTIONS FOUND' + $cRst + "    ")
>> "%PS_M5%" echo     Start-Sleep -Milliseconds 450
>> "%PS_M5%" echo   }
>> "%PS_M5%" echo   [Console]::Write("`r" + $cCrit + '[X_X] FATAL ERROR: NO CONNECTIONS FOUND' + $cRst + "    `n")
>> "%PS_M5%" echo } else {
>> "%PS_M5%" echo   if ($critical.Count -gt 0) { foreach ($c in $critical) { Write-Host ($cCrit + $tagCrit + ' CRITICAL: ' + $c + $cRst) } }
>> "%PS_M5%" echo   if ($nonCrit.Count -gt 0) { foreach ($n in $nonCrit) { Write-Host ($cNonCrit + '[?] NON-CRITICAL: ' + $n + $cRst) } }
>> "%PS_M5%" echo   if ($critical.Count -gt 0 -or $nonCrit.Count -gt 0) {
>> "%PS_M5%" echo     Write-Host ($cOk + '[:D] All other Network Adapters and Systems are fully functional' + $cRst)
>> "%PS_M5%" echo   } else {
>> "%PS_M5%" echo     Write-Host ($cOk + '[:D] All Network Adapters and Systems are fully functional' + $cRst)
>> "%PS_M5%" echo   }
>> "%PS_M5%" echo }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_M5%"
if exist "%PS_M5%" del /f /q "%PS_M5%" >nul 2>&1

echo.
echo %C_SUBHDR%--- Quick Repair Actions ---%C_RESET%
echo.
echo %C_PURPLE%[F] Flush DNS Resolver Cache (ipconfig /flushdns)%C_RESET%
echo %C_PURPLE%[R] Release ^& Renew DHCP IP Lease (auto-saves restore point first)%C_RESET%
echo %C_PURPLE%[A] Full Network Refresh (auto-saves restore point first)%C_RESET%
echo %C_PURPLE%[S] Re-run Troubleshooter Scan%C_RESET%
echo %C_PINK%[B] Back to main menu%C_RESET%
echo.
<nul set /p "=%C_INPUT%Press [F/R/A/S/B]: "
choice /c FRASB /n >nul
set "T_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%T_RC%"=="5" goto MENU
if "%T_RC%"=="4" goto NET_TROUBLESHOOT
if "%T_RC%"=="3" goto T_REFRESH
if "%T_RC%"=="2" goto T_RENEW
if "%T_RC%"=="1" goto T_FLUSH
goto NET_TROUBLESHOOT

:T_FLUSH
echo.
echo.
call :DOT_ANIM "Flushing DNS resolver cache" 2 "no_done"
ipconfig /flushdns >nul 2>&1
if errorlevel 1 (
  call :DOT_ANIM_FAIL
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] NovaNET failed to execute the command (Try running NovaNET with Administrator Privileges?)%C_RESET%"
  echo.
  echo %C_PURPLE%Press any key to re-scan...%C_RESET%
  pause >nul
  goto NET_TROUBLESHOOT
)
call :DOT_ANIM_FINISH
echo %C_GREEN%[:D] DNS cache cleared%C_RESET%
echo.
echo %C_PURPLE%Press any key to re-scan...%C_RESET%
pause >nul
goto NET_TROUBLESHOOT

:T_RENEW
echo.
echo.
call :DOT_ANIM "Saving restore point and renewing DHCP IPv4 lease" 2 "no_done"
call :CREATE_SNAPSHOT "Auto: Before DHCP Release/Renew"
ipconfig /release >nul 2>&1
ipconfig /renew >nul 2>&1
if errorlevel 1 (
  call :DOT_ANIM_FAIL
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] NovaNET failed to execute the command (Try running NovaNET with Administrator Privileges?)%C_RESET%"
  echo.
  echo %C_PURPLE%Press any key to re-scan...%C_RESET%
  pause >nul
  goto NET_TROUBLESHOOT
)
call :DOT_ANIM_FINISH
echo %C_GREEN%[:D] DHCP renewal complete%C_RESET%
echo.
echo %C_PURPLE%Press any key to re-scan...%C_RESET%
pause >nul
goto NET_TROUBLESHOOT

:T_REFRESH
echo.
echo.
call :DOT_ANIM "Saving restore point and running full network refresh" 2 "no_done"
call :CREATE_SNAPSHOT "Auto: Before Full Network Refresh"
ipconfig /release >nul 2>&1
ipconfig /renew >nul 2>&1
ipconfig /flushdns >nul 2>&1
ipconfig /registerdns >nul 2>&1
if errorlevel 1 (
  call :DOT_ANIM_FAIL
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] NovaNET failed to execute the command (Try running NovaNET with Administrator Privileges?)%C_RESET%"
  echo.
  echo %C_PURPLE%Press any key to re-scan...%C_RESET%
  pause >nul
  goto NET_TROUBLESHOOT
)
call :DOT_ANIM_FINISH
echo %C_GREEN%[:D] Full network refresh completed%C_RESET%
echo.
echo %C_PURPLE%Press any key to re-scan...%C_RESET%
pause >nul
goto NET_TROUBLESHOOT

:: ============================================================================
:: [5] SPEED TEST (SINGLE-PROCESS ASYNC EXECUTION)
:: ============================================================================
:SPEED_TEST
cls
echo %C_HEADER%=== [5] NETWORK SPEED TEST ===%C_RESET%
echo.

set "PS_SEL=%TEMP%\novanet_st_sel_%RANDOM%.ps1"
> "%PS_SEL%" echo $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cRst = '%C_RESET%'
>> "%PS_SEL%" echo $r = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Sort-Object RouteMetric ^| Select-Object -First 1
>> "%PS_SEL%" echo $defIdx = if ($r) { $r.InterfaceIndex } else { -1 }
>> "%PS_SEL%" echo $adapters = @(Get-NetAdapter -ErrorAction SilentlyContinue ^| Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -notlike '*Loopback*' })
>> "%PS_SEL%" echo if ($adapters.Count -eq 0) {
>> "%PS_SEL%" echo   Write-Host ($cPur + 'No active network adapters found - defaulting to system route.' + $cRst)
>> "%PS_SEL%" echo   exit 0
>> "%PS_SEL%" echo } elseif ($adapters.Count -eq 1) {
>> "%PS_SEL%" echo   Write-Host ($cPur + 'Single active adapter detected: ' + $cCyn + $adapters[0].Name + $cRst)
>> "%PS_SEL%" echo   exit 1
>> "%PS_SEL%" echo } else {
>> "%PS_SEL%" echo   Write-Host ($cSub + '--- Select Network Adapter ---' + $cRst)
>> "%PS_SEL%" echo   Write-Host ''
>> "%PS_SEL%" echo   for ($i = 0; $i -lt $adapters.Count; $i++) {
>> "%PS_SEL%" echo     $tag = if ($adapters[$i].ifIndex -eq $defIdx) { ' ' + $cGrn + '[Default Route]' + $cRst } else { '' }
>> "%PS_SEL%" echo     Write-Host ($cPur + '[' + ($i + 1) + '] ' + $cCyn + $adapters[$i].Name + $cPur + ' (' + $adapters[$i].InterfaceDescription + ')' + $tag + $cRst)
>> "%PS_SEL%" echo   }
>> "%PS_SEL%" echo   exit 2
>> "%PS_SEL%" echo }

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SEL%"
set "SEL_MODE=%ERRORLEVEL%"
if exist "%PS_SEL%" del /f /q "%PS_SEL%" >nul 2>&1

set "AD_CHOICE="
if "%SEL_MODE%"=="1" set "AD_CHOICE=1"
if "%SEL_MODE%"=="2" (
  echo.
  <nul set /p "=%C_INPUT%Select adapter number (or Enter for default): %C_RESET%"
  set /p "AD_CHOICE="
)

echo.
set "PS_ST=%TEMP%\novanet_st_%RANDOM%.ps1"
> "%PS_ST%" echo $esc = '%ESC%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cSub = '%C_SUBHDR%'; $cInp = '%C_INPUT%'; $cRed = '%C_RED_BRIGHT%'; $cOrg = '%C_ORANGE%'; $cGrn = '%C_GREEN%'; $cRst = '%C_RESET%'
>> "%PS_ST%" echo $choiceRaw = '%AD_CHOICE%'.Trim()
>> "%PS_ST%" echo $adapters = @(Get-NetAdapter -ErrorAction SilentlyContinue ^| Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -notlike '*Loopback*' })
>> "%PS_ST%" echo $targetNic = $null
>> "%PS_ST%" echo if ($choiceRaw -match '^\d+$') {
>> "%PS_ST%" echo   $idx = [int]$choiceRaw - 1
>> "%PS_ST%" echo   if ($idx -ge 0 -and $idx -lt $adapters.Count) { $targetNic = $adapters[$idx] }
>> "%PS_ST%" echo }
>> "%PS_ST%" echo if (-not $targetNic) {
>> "%PS_ST%" echo   $r = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Sort-Object RouteMetric ^| Select-Object -First 1
>> "%PS_ST%" echo   if ($r) { $targetNic = Get-NetAdapter -InterfaceIndex $r.InterfaceIndex -ErrorAction SilentlyContinue }
>> "%PS_ST%" echo   if (-not $targetNic -and $adapters.Count -gt 0) { $targetNic = $adapters[0] }
>> "%PS_ST%" echo }
>> "%PS_ST%" echo $adapterName = if ($targetNic) { $targetNic.Name } else { 'Default Interface' }
>> "%PS_ST%" echo $addedRoutes = @()
>> "%PS_ST%" echo if ($targetNic) {
>> "%PS_ST%" echo   $nicGw = (Get-NetRoute -InterfaceIndex $targetNic.ifIndex -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Sort-Object RouteMetric ^| Select-Object -First 1).NextHop
>> "%PS_ST%" echo   if ($nicGw -and $nicGw -ne '0.0.0.0') {
>> "%PS_ST%" echo     $cfIps = @()
>> "%PS_ST%" echo     try { $cfIps = [System.Net.Dns]::GetHostAddresses('speed.cloudflare.com') ^| Where-Object { $_.AddressFamily -eq 'InterNetwork' } ^| ForEach-Object { $_.IPAddressToString } } catch {}
>> "%PS_ST%" echo     $targets = @('8.8.8.8') + $cfIps ^| Select-Object -Unique
>> "%PS_ST%" echo     foreach ($tIp in $targets) {
>> "%PS_ST%" echo       try {
>> "%PS_ST%" echo         New-NetRoute -DestinationPrefix ($tIp + '/32') -InterfaceIndex $targetNic.ifIndex -NextHop $nicGw -RouteMetric 1 -ErrorAction Stop ^| Out-Null
>> "%PS_ST%" echo         $addedRoutes += $tIp
>> "%PS_ST%" echo       } catch {}
>> "%PS_ST%" echo     }
>> "%PS_ST%" echo   }
>> "%PS_ST%" echo }
>> "%PS_ST%" echo function Update-Pct { param([int]$pct) $pCol = if ($pct -ge 91) { $cGrn } elseif ($pct -ge 34) { $cOrg } else { $cRed }; [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Running Network Speed Checks On: ' + $cCyn + $adapterName + ' ' + $pCol + '[' + $pct + '%%]' + $cRst) }
>> "%PS_ST%" echo Update-Pct 0
>> "%PS_ST%" echo $pingMs = 'N/A'
>> "%PS_ST%" echo $dlMbps = 'N/A'
>> "%PS_ST%" echo $ulMbps = 'N/A'
>> "%PS_ST%" echo try {
>> "%PS_ST%" echo   try {
>> "%PS_ST%" echo     $p = New-Object System.Net.NetworkInformation.Ping; $times = @()
>> "%PS_ST%" echo     1..4 ^| ForEach-Object { Update-Pct ($_ * 5); $res = $p.Send('8.8.8.8', 1500); if ($res.Status -eq 'Success') { $times += $res.RoundtripTime } }
>> "%PS_ST%" echo     if ($times.Count -gt 0) { $pingMs = ([math]::Round((($times ^| Measure-Object -Average).Average), 1)).ToString() + ' ms' }
>> "%PS_ST%" echo   } catch {}
>> "%PS_ST%" echo   Update-Pct 20
>> "%PS_ST%" echo   try {
>> "%PS_ST%" echo     $wc = New-Object System.Net.WebClient; $sw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_ST%" echo     $t = $wc.DownloadDataTaskAsync('https://speed.cloudflare.com/__down?bytes=25000000')
>> "%PS_ST%" echo     $dlPct = 20
>> "%PS_ST%" echo     while (-not $t.Wait(150)) { if ($sw.Elapsed.TotalSeconds -gt 20) { $wc.CancelAsync(); break }; if ($dlPct -lt 59) { $dlPct++ }; Update-Pct $dlPct }
>> "%PS_ST%" echo     $sw.Stop(); if ($t.Status -eq 'RanToCompletion' -and $t.Result.Length -gt 0) { $mbps = (($t.Result.Length * 8) / 1e6) / [math]::Max($sw.Elapsed.TotalSeconds, 0.01); $dlMbps = ([math]::Round($mbps, 2)).ToString() + ' Mbps' }
>> "%PS_ST%" echo   } catch {}
>> "%PS_ST%" echo   Update-Pct 60
>> "%PS_ST%" echo   try {
>> "%PS_ST%" echo     $payload = New-Object byte[] 10000000; $wc2 = New-Object System.Net.WebClient; $sw2 = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_ST%" echo     $t2 = $wc2.UploadDataTaskAsync('https://speed.cloudflare.com/__up', 'POST', $payload)
>> "%PS_ST%" echo     $ulPct = 60
>> "%PS_ST%" echo     while (-not $t2.Wait(150)) { if ($sw2.Elapsed.TotalSeconds -gt 20) { $wc2.CancelAsync(); break }; if ($ulPct -lt 99) { $ulPct++ }; Update-Pct $ulPct }
>> "%PS_ST%" echo     $sw2.Stop(); if ($t2.Status -eq 'RanToCompletion') { $mbps2 = (($payload.Length * 8) / 1e6) / [math]::Max($sw2.Elapsed.TotalSeconds, 0.01); $ulMbps = ([math]::Round($mbps2, 2)).ToString() + ' Mbps' }
>> "%PS_ST%" echo   } catch {}
>> "%PS_ST%" echo } finally {
>> "%PS_ST%" echo   foreach ($rIp in $addedRoutes) {
>> "%PS_ST%" echo     Remove-NetRoute -DestinationPrefix ($rIp + '/32') -InterfaceIndex $targetNic.ifIndex -Confirm:$false -ErrorAction SilentlyContinue
>> "%PS_ST%" echo   }
>> "%PS_ST%" echo }
>> "%PS_ST%" echo Update-Pct 100
>> "%PS_ST%" echo Write-Host ''; Write-Host ''
>> "%PS_ST%" echo Write-Host ($cSub + '--- Speed Test Results (Target: 8.8.8.8 / Cloudflare Endpoint) ---' + $cRst)
>> "%PS_ST%" echo Write-Host ''
>> "%PS_ST%" echo Write-Host ($cSub + 'Ping     : ' + $cInp + $pingMs + $cRst)
>> "%PS_ST%" echo Write-Host ($cSub + 'Download : ' + $cInp + $dlMbps + $cRst)
>> "%PS_ST%" echo Write-Host ($cSub + 'Upload   : ' + $cInp + $ulMbps + $cRst)

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_ST%"
if exist "%PS_ST%" del /f /q "%PS_ST%" >nul 2>&1

:ST_POST_MENU
echo.
echo %C_SUBHDR%--- Next Actions ---%C_RESET%
echo.
echo %C_PURPLE%[T] Test another / re-run adapter speed test%C_RESET%
echo %C_PINK%[B] Back to main menu%C_RESET%
echo.
<nul set /p "=%C_INPUT%Press [T/B]: "
choice /c TB /n >nul
set "ST_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%ST_RC%"=="2" goto MENU
if "%ST_RC%"=="1" goto SPEED_TEST
goto ST_POST_MENU

:: ============================================================================
:: [6] LIVE LATENCY & THROUGHPUT MONITOR (SOLID BLOCK ASCII GRAPH)
:: ============================================================================
:LIVE_MONITOR
cls
echo %C_HEADER%=== [6] LIVE LATENCY ^& THROUGHPUT MONITOR ===%C_RESET%
echo.
:LM_TARGET_PROMPT
<nul set /p "=%C_INPUT%Enter Target IP or Hostname (default 1.1.1.1, or B to cancel): "
set "LM_TARGET="
set /p "LM_TARGET="
<nul set /p "=%C_RESET%"
if defined LM_TARGET set "LM_TARGET=!LM_TARGET:"=!"
if /I "!LM_TARGET!"=="B" goto MENU
if "!LM_TARGET!"=="" set "LM_TARGET=1.1.1.1"
if "!LM_TARGET!" neq "!LM_TARGET: =!" (
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Target cannot contain spaces. Enter a valid IP or hostname.%C_RESET%"
  goto LM_TARGET_PROMPT
)

:LM_PORT_PROMPT
<nul set /p "=%C_INPUT%Enter TCP Port to probe (default ICMP Ping, 1-65535, or B to cancel): "
set "LM_PORT="
set /p "LM_PORT="
<nul set /p "=%C_RESET%"
if defined LM_PORT set "LM_PORT=!LM_PORT:"=!"
if /I "!LM_PORT!"=="B" goto MENU
if "!LM_PORT!"=="" set "LM_PORT=ICMP"
if /I not "!LM_PORT!"=="ICMP" (
  set "LM_P_ERR=0"
  for /f "delims=0123456789" %%N in ("!LM_PORT!") do set "LM_P_ERR=1"
  if "!LM_P_ERR!"=="0" (
    if !LM_PORT! LSS 1 set "LM_P_ERR=1"
    if !LM_PORT! GTR 65535 set "LM_P_ERR=1"
  )
  if "!LM_P_ERR!"=="1" (
    cmd /v:off /c "echo %C_RED_BRIGHT%[!] Invalid port. Enter 1-65535 or press Enter for ICMP Ping.%C_RESET%"
    goto LM_PORT_PROMPT
  )
)

set "NOVANET_LM_TARGET=!LM_TARGET!"
set "NOVANET_LM_PORT=!LM_PORT!"
cls

set "PS_LM=%TEMP%\novanet_lm_%RANDOM%.ps1"
> "%PS_LM%" echo $cHdr = '%C_HEADER%'; $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cGry = '%C_DARK_GREY%'; $cRst = '%C_RESET%'
>> "%PS_LM%" echo $target = $env:NOVANET_LM_TARGET.Trim()
>> "%PS_LM%" echo $portRaw = $env:NOVANET_LM_PORT.Trim()
>> "%PS_LM%" echo $useTcp = ($portRaw -ine 'ICMP')
>> "%PS_LM%" echo $tcpPort = if ($useTcp) { [int]$portRaw } else { 0 }
>> "%PS_LM%" echo $modeLabel = if ($useTcp) { $target + ':' + $tcpPort + ' (TCP)' } else { $target + ' (ICMP)' }
>> "%PS_LM%" echo $defRoute = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Sort-Object RouteMetric ^| Select-Object -First 1
>> "%PS_LM%" echo $nicName = $null
>> "%PS_LM%" echo if ($defRoute) { $nicObj = Get-NetAdapter -InterfaceIndex $defRoute.InterfaceIndex -ErrorAction SilentlyContinue; if ($nicObj) { $nicName = $nicObj.Name } }
>> "%PS_LM%" echo if (-not $nicName) { $nicObj = Get-NetAdapter -ErrorAction SilentlyContinue ^| Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -notlike '*Loopback*' } ^| Select-Object -First 1; if ($nicObj) { $nicName = $nicObj.Name } }
>> "%PS_LM%" echo $width = 24; $rows = 6
>> "%PS_LM%" echo $latHist = New-Object System.Collections.Generic.List[double]
>> "%PS_LM%" echo $spdHist = New-Object System.Collections.Generic.List[double]
>> "%PS_LM%" echo $sent = 0; $lost = 0; $peakMbps = 0.0
>> "%PS_LM%" echo $prevBytes = 0; $prevSw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_LM%" echo if ($nicName) { $st0 = Get-NetAdapterStatistics -Name $nicName -ErrorAction SilentlyContinue; if ($st0) { $prevBytes = [double]($st0.ReceivedBytes + $st0.SentBytes) } }
>> "%PS_LM%" echo $pinger = New-Object System.Net.NetworkInformation.Ping
>> "%PS_LM%" echo $block = [string][char]0x2588
>> "%PS_LM%" echo $shade = [string][char]0x2591
>> "%PS_LM%" echo try {
>> "%PS_LM%" echo   [Console]::CursorVisible = $false
>> "%PS_LM%" echo   while ($true) {
>> "%PS_LM%" echo     $tickSw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_LM%" echo     $sent++; $curMs = -1.0
>> "%PS_LM%" echo     if ($useTcp) {
>> "%PS_LM%" echo       $tcp = New-Object System.Net.Sockets.TcpClient
>> "%PS_LM%" echo       $sw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_LM%" echo       try {
>> "%PS_LM%" echo         $iar = $tcp.BeginConnect($target, $tcpPort, $null, $null)
>> "%PS_LM%" echo         if ($iar.AsyncWaitHandle.WaitOne(900, $false) -and $tcp.Connected) { $tcp.EndConnect($iar); $sw.Stop(); $curMs = [math]::Round($sw.Elapsed.TotalMilliseconds, 1) } else { $lost++ }
>> "%PS_LM%" echo       } catch { $lost++ } finally { $tcp.Close() }
>> "%PS_LM%" echo     } else {
>> "%PS_LM%" echo       try {
>> "%PS_LM%" echo         $res = $pinger.Send($target, 900)
>> "%PS_LM%" echo         if ($res.Status -eq 'Success') { $curMs = [math]::Round([double]$res.RoundtripTime, 1) } else { $lost++ }
>> "%PS_LM%" echo       } catch { $lost++ }
>> "%PS_LM%" echo     }
>> "%PS_LM%" echo     $curMbps = 0.0
>> "%PS_LM%" echo     if ($nicName) {
>> "%PS_LM%" echo       $st1 = Get-NetAdapterStatistics -Name $nicName -ErrorAction SilentlyContinue
>> "%PS_LM%" echo       $elSec = [math]::Max($prevSw.Elapsed.TotalSeconds, 0.05)
>> "%PS_LM%" echo       if ($st1) {
>> "%PS_LM%" echo         $nowBytes = [double]($st1.ReceivedBytes + $st1.SentBytes)
>> "%PS_LM%" echo         $deltaB = [math]::Max($nowBytes - $prevBytes, 0)
>> "%PS_LM%" echo         $curMbps = [math]::Round((($deltaB * 8) / 1e6) / $elSec, 2)
>> "%PS_LM%" echo         $prevBytes = $nowBytes; $prevSw.Restart()
>> "%PS_LM%" echo       }
>> "%PS_LM%" echo     }
>> "%PS_LM%" echo     if ($curMbps -gt $peakMbps) { $peakMbps = $curMbps }
>> "%PS_LM%" echo     $latHist.Add($curMs); if ($latHist.Count -gt $width) { $latHist.RemoveAt(0) }
>> "%PS_LM%" echo     $spdHist.Add($curMbps); if ($spdHist.Count -gt $width) { $spdHist.RemoveAt(0) }
>> "%PS_LM%" echo     $validLats = @($latHist ^| Where-Object { $_ -ge 0 })
>> "%PS_LM%" echo     $lastStr = if ($curMs -ge 0) { $curMs.ToString('0.0') + ' ms' } else { 'TIMEOUT' }
>> "%PS_LM%" echo     $avgMs = if ($validLats.Count -gt 0) { [math]::Round((($validLats ^| Measure-Object -Average).Average), 1) } else { 0.0 }
>> "%PS_LM%" echo     $maxMs = if ($validLats.Count -gt 0) { [math]::Round((($validLats ^| Measure-Object -Maximum).Maximum), 1) } else { 0.0 }
>> "%PS_LM%" echo     $lossPct = [math]::Round(($lost / [math]::Max($sent, 1)) * 100, 1)
>> "%PS_LM%" echo     $latCeil = [math]::Max(50.0, [math]::Ceiling($maxMs / 10.0) * 10.0)
>> "%PS_LM%" echo     $spdCeil = [math]::Max(20.0, [math]::Ceiling($peakMbps / 10.0) * 10.0)
>> "%PS_LM%" echo     [Console]::SetCursorPosition(0, 0)
>> "%PS_LM%" echo     $sb = New-Object System.Text.StringBuilder
>> "%PS_LM%" echo     [void]$sb.AppendLine($cHdr + '=== [6] LIVE LATENCY ^& THROUGHPUT MONITOR ===' + $cRst + '          ')
>> "%PS_LM%" echo     [void]$sb.AppendLine('')
>> "%PS_LM%" echo     [void]$sb.AppendLine($cSub + 'Target: ' + $cCyn + $modeLabel + $cSub + '  ^|  NIC: ' + $cPur + $(if ($nicName) { $nicName } else { 'Default' }) + $cSub + '  ^|  Samples: ' + $cYel + $sent + $cRst + '          ')
>> "%PS_LM%" echo     [void]$sb.AppendLine('')
>> "%PS_LM%" echo     $lastCol = if ($curMs -lt 0) { $cRed } elseif ($curMs -ge 100) { $cRed } elseif ($curMs -ge 45) { $cOrg } else { $cGrn }
>> "%PS_LM%" echo     [void]$sb.AppendLine($cSub + 'Delay (ms)   ' + $cPur + 'Last: ' + $lastCol + $lastStr + $cPur + '  ^|  Avg: ' + $cCyn + $avgMs.ToString('0.0') + ' ms' + $cPur + '  ^|  Max: ' + $cYel + $maxMs.ToString('0.0') + ' ms' + $cPur + '  ^|  Loss: ' + $cRed + $lossPct + '%%' + $cRst + '          ')
>> "%PS_LM%" echo     for ($r = $rows; $r -ge 1; $r--) {
>> "%PS_LM%" echo       $tickVal = [math]::Round(($latCeil / $rows) * $r)
>> "%PS_LM%" echo       $line = $cGry + ('{0,4}ms ' -f $tickVal) + $cSub + '^| '
>> "%PS_LM%" echo       for ($c = 0; $c -lt $width; $c++) {
>> "%PS_LM%" echo         $idx = $c - ($width - $latHist.Count)
>> "%PS_LM%" echo         if ($idx -lt 0) { $line += $cGry + $shade + ' ' }
>> "%PS_LM%" echo         else {
>> "%PS_LM%" echo           $v = $latHist[$idx]
>> "%PS_LM%" echo           if ($v -lt 0) { $line += $(if ($r -eq 1) { $cRed + 'X ' } else { $cGry + $shade + ' ' }) }
>> "%PS_LM%" echo           else {
>> "%PS_LM%" echo             $h = [math]::Max(1, [math]::Round(($v / $latCeil) * $rows))
>> "%PS_LM%" echo             if ($h -ge $r) {
>> "%PS_LM%" echo               $bCol = if ($v -ge 100) { $cRed } elseif ($v -ge 45) { $cOrg } else { $cGrn }
>> "%PS_LM%" echo               $line += $bCol + $block + ' '
>> "%PS_LM%" echo             } else { $line += $cGry + $shade + ' ' }
>> "%PS_LM%" echo           }
>> "%PS_LM%" echo         }
>> "%PS_LM%" echo       }
>> "%PS_LM%" echo       [void]$sb.AppendLine($line + $cRst)
>> "%PS_LM%" echo     }
>> "%PS_LM%" echo     [void]$sb.AppendLine($cSub + '       +' + ('-' * ($width * 2)) + '^> time' + $cRst)
>> "%PS_LM%" echo     [void]$sb.AppendLine('')
>> "%PS_LM%" echo     [void]$sb.AppendLine($cSub + 'Speed (Mbps) ' + $cPur + 'Live NIC: ' + $cGrn + $curMbps.ToString('0.00') + ' Mbps' + $cPur + '  ^|  Session Peak: ' + $cCyn + $peakMbps.ToString('0.00') + ' Mbps' + $cRst + '          ')
>> "%PS_LM%" echo     for ($r = $rows; $r -ge 1; $r--) {
>> "%PS_LM%" echo       $tickSpd = [math]::Round(($spdCeil / $rows) * $r)
>> "%PS_LM%" echo       $line = $cGry + ('{0,4}M  ' -f $tickSpd) + $cSub + '^| '
>> "%PS_LM%" echo       for ($c = 0; $c -lt $width; $c++) {
>> "%PS_LM%" echo         $idx = $c - ($width - $spdHist.Count)
>> "%PS_LM%" echo         if ($idx -lt 0) { $line += $cGry + $shade + ' ' }
>> "%PS_LM%" echo         else {
>> "%PS_LM%" echo           $sVal = $spdHist[$idx]
>> "%PS_LM%" echo           $h = if ($sVal -gt 0) { [math]::Max(1, [math]::Round(($sVal / $spdCeil) * $rows)) } else { 0 }
>> "%PS_LM%" echo           if ($h -ge $r) {
>> "%PS_LM%" echo             $sCol = if ($sVal -ge ($spdCeil * 0.7)) { $cGrn } elseif ($sVal -ge ($spdCeil * 0.3)) { $cCyn } else { $cPur }
>> "%PS_LM%" echo             $line += $sCol + $block + ' '
>> "%PS_LM%" echo           } else { $line += $cGry + $shade + ' ' }
>> "%PS_LM%" echo         }
>> "%PS_LM%" echo       }
>> "%PS_LM%" echo       [void]$sb.AppendLine($line + $cRst)
>> "%PS_LM%" echo     }
>> "%PS_LM%" echo     [void]$sb.AppendLine($cSub + '       +' + ('-' * ($width * 2)) + '^> time' + $cRst)
>> "%PS_LM%" echo     [void]$sb.AppendLine('')
>> "%PS_LM%" echo     [void]$sb.AppendLine($cPur + '[R] Reset Graph History    ' + $cPink + '[Q / B] Stop ^& Return to Main Menu' + $cRst + '          ')
>> "%PS_LM%" echo     [Console]::Write($sb.ToString())
>> "%PS_LM%" echo     $exitLoop = $false
>> "%PS_LM%" echo     while ($tickSw.ElapsedMilliseconds -lt 1000) {
>> "%PS_LM%" echo       if ([Console]::KeyAvailable) {
>> "%PS_LM%" echo         $k = [Console]::ReadKey($true)
>> "%PS_LM%" echo         if ($k.Key -eq 'Q' -or $k.Key -eq 'B' -or $k.Key -eq 'Escape') { $exitLoop = $true; break }
>> "%PS_LM%" echo         if ($k.Key -eq 'R') { $latHist.Clear(); $spdHist.Clear(); $sent = 0; $lost = 0; $peakMbps = 0.0; break }
>> "%PS_LM%" echo       }
>> "%PS_LM%" echo       Start-Sleep -Milliseconds 40
>> "%PS_LM%" echo     }
>> "%PS_LM%" echo     if ($exitLoop) { break }
>> "%PS_LM%" echo   }
>> "%PS_LM%" echo } finally { [Console]::CursorVisible = $true }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_LM%"
if exist "%PS_LM%" del /f /q "%PS_LM%" >nul 2>&1
set "NOVANET_LM_TARGET="
set "NOVANET_LM_PORT="
goto MENU

:: ============================================================================
:: [7] LOCAL AI API LATENCY & TTFT PROBE
:: ============================================================================
:AI_LATENCY
cls
echo %C_HEADER%=== [7] LOCAL AI API LATENCY ^& TTFT PROBE ===%C_RESET%
echo.
:AI_HOST_PROMPT
<nul set /p "=%C_INPUT%Enter Local AI Host IP/hostname (default 127.0.0.1, or B to cancel): "
set "AI_HOST="
set /p "AI_HOST="
<nul set /p "=%C_RESET%"
if defined AI_HOST set "AI_HOST=!AI_HOST:"=!"
if /I "!AI_HOST!"=="B" goto MENU
if "!AI_HOST!"=="" set "AI_HOST=127.0.0.1"
if "!AI_HOST!" neq "!AI_HOST: =!" (
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Host cannot contain spaces. Enter a valid IP or hostname.%C_RESET%"
  goto AI_HOST_PROMPT
)

:AI_PORT_PROMPT
<nul set /p "=%C_INPUT%Enter API Port (default AUTO-SCAN common AI ports, or B to cancel): "
set "AI_PORT="
set /p "AI_PORT="
<nul set /p "=%C_RESET%"
if defined AI_PORT set "AI_PORT=!AI_PORT:"=!"
if /I "!AI_PORT!"=="B" goto MENU
if "!AI_PORT!"=="" set "AI_PORT=AUTO"
if /I not "!AI_PORT!"=="AUTO" (
  set "AI_P_ERR=0"
  for /f "delims=0123456789" %%N in ("!AI_PORT!") do set "AI_P_ERR=1"
  if "!AI_P_ERR!"=="0" (
    if !AI_PORT! LSS 1 set "AI_P_ERR=1"
    if !AI_PORT! GTR 65535 set "AI_P_ERR=1"
  )
  if "!AI_P_ERR!"=="1" (
    cmd /v:off /c "echo %C_RED_BRIGHT%[!] Invalid port. Enter 1-65535 or press Enter for AUTO-SCAN.%C_RESET%"
    goto AI_PORT_PROMPT
  )
)

set "NOVANET_AI_HOST=!AI_HOST!"
set "NOVANET_AI_PORT=!AI_PORT!"
echo.
echo.

set "PS_AI=%TEMP%\novanet_ai_%RANDOM%.ps1"
> "%PS_AI%" echo $esc = '%ESC%'; $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cRst = '%C_RESET%'
>> "%PS_AI%" echo $target = $env:NOVANET_AI_HOST.Trim()
>> "%PS_AI%" echo $portIn = $env:NOVANET_AI_PORT.Trim()
>> "%PS_AI%" echo function Update-AiPct { param([int]$pct) $pCol = if ($pct -ge 91) { $cGrn } elseif ($pct -ge 34) { $cOrg } else { $cRed }; [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Probing Local AI inference endpoints on ' + $cCyn + $target + ' ' + $pCol + '[' + $pct + '%%]' + $cRst) }
>> "%PS_AI%" echo Update-AiPct 5
>> "%PS_AI%" echo $knownPorts = @(
>> "%PS_AI%" echo   @{ Port = 11434; Engine = 'Ollama' },
>> "%PS_AI%" echo   @{ Port = 1234;  Engine = 'LM Studio' },
>> "%PS_AI%" echo   @{ Port = 9931;  Engine = 'llama-server (default)' },
>> "%PS_AI%" echo   @{ Port = 8080;  Engine = 'llama.cpp / LocalAI' },
>> "%PS_AI%" echo   @{ Port = 8000;  Engine = 'vLLM' },
>> "%PS_AI%" echo   @{ Port = 3000;  Engine = 'Open WebUI' },
>> "%PS_AI%" echo   @{ Port = 8188;  Engine = 'ComfyUI' }
>> "%PS_AI%" echo )
>> "%PS_AI%" echo $scanList = if ($portIn -ieq 'AUTO') { $knownPorts } else { @(@{ Port = [int]$portIn; Engine = 'Custom AI Endpoint' }) }
>> "%PS_AI%" echo $activeEndpoints = New-Object System.Collections.Generic.List[object]
>> "%PS_AI%" echo $idx = 0; $count = [math]::Max($scanList.Count, 1)
>> "%PS_AI%" echo foreach ($item in $scanList) {
>> "%PS_AI%" echo   $idx++; Update-AiPct ([math]::Min(10 + [math]::Round(($idx / $count) * 40), 50))
>> "%PS_AI%" echo   $p = $item.Port
>> "%PS_AI%" echo   $tcp = New-Object System.Net.Sockets.TcpClient
>> "%PS_AI%" echo   $sw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AI%" echo   $iar = $tcp.BeginConnect($target, $p, $null, $null)
>> "%PS_AI%" echo   if ($iar.AsyncWaitHandle.WaitOne(350, $false) -and $tcp.Connected) {
>> "%PS_AI%" echo     try { $tcp.EndConnect($iar); $sw.Stop(); $tcp.Close(); $activeEndpoints.Add([PSCustomObject]@{ Port = $p; Engine = $item.Engine; TcpMs = [math]::Round($sw.Elapsed.TotalMilliseconds, 2) }) } catch { $tcp.Close() }
>> "%PS_AI%" echo   } else { $tcp.Close() }
>> "%PS_AI%" echo }
>> "%PS_AI%" echo Update-AiPct 55
>> "%PS_AI%" echo $bindWarn = $false
>> "%PS_AI%" echo if ($target -eq '127.0.0.1' -or $target -ieq 'localhost') {
>> "%PS_AI%" echo   $localListen = @(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue ^| Where-Object { $_.LocalPort -in @(11434,1234,9931,8080,8000,3000,8188) -and ($_.LocalAddress -eq '127.0.0.1' -or $_.LocalAddress -eq '::1') })
>> "%PS_AI%" echo   if ($localListen.Count -gt 0) { $bindWarn = $true }
>> "%PS_AI%" echo }
>> "%PS_AI%" echo $probeResults = New-Object System.Collections.Generic.List[object]
>> "%PS_AI%" echo $epIdx = 0; $epTotal = [math]::Max($activeEndpoints.Count, 1)
>> "%PS_AI%" echo foreach ($ep in $activeEndpoints) {
>> "%PS_AI%" echo   $epIdx++; Update-AiPct ([math]::Min(60 + [math]::Round(($epIdx / $epTotal) * 35), 95))
>> "%PS_AI%" echo   $baseUrl = 'http://' + $target + ':' + $ep.Port
>> "%PS_AI%" echo   $models = @(); $apiMs = 'N/A'; $ttftMs = 'N/A'; $probeModel = 'None'
>> "%PS_AI%" echo   try {
>> "%PS_AI%" echo     $swApi = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AI%" echo     $resp = Invoke-RestMethod -Uri ($baseUrl + '/v1/models') -Method Get -TimeoutSec 3 -ErrorAction Stop
>> "%PS_AI%" echo     $swApi.Stop(); $apiMs = ([math]::Round($swApi.Elapsed.TotalMilliseconds, 1)).ToString() + ' ms'
>> "%PS_AI%" echo     if ($resp.data) { $models = @($resp.data ^| ForEach-Object { $_.id }) }
>> "%PS_AI%" echo   } catch {
>> "%PS_AI%" echo     try {
>> "%PS_AI%" echo       $swApi2 = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AI%" echo       $resp2 = Invoke-RestMethod -Uri ($baseUrl + '/api/tags') -Method Get -TimeoutSec 3 -ErrorAction Stop
>> "%PS_AI%" echo       $swApi2.Stop(); $apiMs = ([math]::Round($swApi2.Elapsed.TotalMilliseconds, 1)).ToString() + ' ms'
>> "%PS_AI%" echo       if ($resp2.models) { $models = @($resp2.models ^| ForEach-Object { $_.name }) }
>> "%PS_AI%" echo     } catch {}
>> "%PS_AI%" echo   }
>> "%PS_AI%" echo   if ($models.Count -gt 0) {
>> "%PS_AI%" echo     $probeModel = $models[0]
>> "%PS_AI%" echo     try {
>> "%PS_AI%" echo       $body = (@{ model = $probeModel; messages = @(@{ role = 'user'; content = 'hi' }); max_tokens = 1; stream = $false } ^| ConvertTo-Json -Depth 4 -Compress)
>> "%PS_AI%" echo       $swInf = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AI%" echo       $null = Invoke-RestMethod -Uri ($baseUrl + '/v1/chat/completions') -Method Post -ContentType 'application/json' -Body $body -TimeoutSec 12 -ErrorAction Stop
>> "%PS_AI%" echo       $swInf.Stop(); $ttftMs = ([math]::Round($swInf.Elapsed.TotalMilliseconds, 1)).ToString() + ' ms'
>> "%PS_AI%" echo     } catch { $ttftMs = 'Busy / Unsupported' }
>> "%PS_AI%" echo   }
>> "%PS_AI%" echo   $probeResults.Add([PSCustomObject]@{ Port = $ep.Port; Engine = $ep.Engine; TcpMs = ($ep.TcpMs.ToString() + ' ms'); ApiMs = $apiMs; TtftMs = $ttftMs; ModelCount = $models.Count; TopModel = $probeModel; AllModels = ($models -join ', ') })
>> "%PS_AI%" echo }
>> "%PS_AI%" echo Update-AiPct 100
>> "%PS_AI%" echo Write-Host ''; Write-Host ''
>> "%PS_AI%" echo Write-Host ($cSub + '--- Local AI Endpoint Audit (' + $target + ') ---' + $cRst)
>> "%PS_AI%" echo Write-Host ''
>> "%PS_AI%" echo if ($probeResults.Count -eq 0) {
>> "%PS_AI%" echo   Write-Host ($cRed + '[!] No active Local AI API endpoints responded on ' + $target + $cRst)
>> "%PS_AI%" echo   Write-Host ($cPur + '    Checked ports: 11434 (Ollama), 1234 (LM Studio), 9931/8080 (llama-server), 8000 (vLLM), 3000, 8188' + $cRst)
>> "%PS_AI%" echo } else {
>> "%PS_AI%" echo   foreach ($r in $probeResults) {
>> "%PS_AI%" echo     Write-Host ($cSub + 'Service      : ' + $cCyn + $r.Engine + ' (Port ' + $r.Port + ')' + $cRst)
>> "%PS_AI%" echo     Write-Host ($cSub + 'TCP Handshake: ' + $cGrn + $r.TcpMs + $cSub + '  ^|  Models API: ' + $cGrn + $r.ApiMs + $cSub + '  ^|  1-Token TTFT: ' + $cYel + $r.TtftMs + $cRst)
>> "%PS_AI%" echo     $mList = if ($r.AllModels) { $r.AllModels } else { 'No models currently loaded in VRAM' }
>> "%PS_AI%" echo     Write-Host ($cSub + 'Loaded Models: ' + $cPur + $mList + $cRst)
>> "%PS_AI%" echo     Write-Host ''
>> "%PS_AI%" echo   }
>> "%PS_AI%" echo }
>> "%PS_AI%" echo if ($bindWarn) {
>> "%PS_AI%" echo   Write-Host ($cOrg + '[?] LAN VISIBILITY NOTE: An AI server on this PC is bound to 127.0.0.1 (localhost only).' + $cRst)
>> "%PS_AI%" echo   Write-Host ($cPur + '    Other PCs on your LAN cannot reach it unless bound to 0.0.0.0 (e.g. OLLAMA_HOST=0.0.0.0).' + $cRst)
>> "%PS_AI%" echo }

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_AI%"
if exist "%PS_AI%" del /f /q "%PS_AI%" >nul 2>&1
set "NOVANET_AI_HOST="
set "NOVANET_AI_PORT="

echo.
echo %C_SUBHDR%--- Options ---%C_RESET%
echo.
echo %C_PURPLE%[R] Re-run Probe on Same Target%C_RESET%
echo %C_PURPLE%[C] Change Target Host / Port%C_RESET%
echo %C_PINK%[B] Back to main menu%C_RESET%
echo.
<nul set /p "=%C_INPUT%Press [R/C/B]: "
choice /c RCB /n >nul
set "AI_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%AI_RC%"=="3" goto MENU
if "%AI_RC%"=="2" goto AI_LATENCY
set "NOVANET_AI_HOST=!AI_HOST!"
set "NOVANET_AI_PORT=!AI_PORT!"
cls
echo %C_HEADER%=== [7] LOCAL AI API LATENCY ^& TTFT PROBE ===%C_RESET%
echo.
goto AI_RERUN_DIRECT

:AI_RERUN_DIRECT
set "PS_AI=%TEMP%\novanet_ai_%RANDOM%.ps1"
> "%PS_AI%" echo $esc = '%ESC%'; $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cRst = '%C_RESET%'
>> "%PS_AI%" echo $target = $env:NOVANET_AI_HOST.Trim()
>> "%PS_AI%" echo $portIn = $env:NOVANET_AI_PORT.Trim()
>> "%PS_AI%" echo function Update-AiPct { param([int]$pct) $pCol = if ($pct -ge 91) { $cGrn } elseif ($pct -ge 34) { $cOrg } else { $cRed }; [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Probing Local AI inference endpoints on ' + $cCyn + $target + ' ' + $pCol + '[' + $pct + '%%]' + $cRst) }
>> "%PS_AI%" echo Update-AiPct 5
>> "%PS_AI%" echo $knownPorts = @( @{ Port = 11434; Engine = 'Ollama' }, @{ Port = 1234; Engine = 'LM Studio' }, @{ Port = 9931; Engine = 'llama-server (default)' }, @{ Port = 8080; Engine = 'llama.cpp / LocalAI' }, @{ Port = 8000; Engine = 'vLLM' }, @{ Port = 3000; Engine = 'Open WebUI' }, @{ Port = 8188; Engine = 'ComfyUI' } )
>> "%PS_AI%" echo $scanList = if ($portIn -ieq 'AUTO') { $knownPorts } else { @(@{ Port = [int]$portIn; Engine = 'Custom AI Endpoint' }) }
>> "%PS_AI%" echo $activeEndpoints = New-Object System.Collections.Generic.List[object]
>> "%PS_AI%" echo $idx = 0; $count = [math]::Max($scanList.Count, 1)
>> "%PS_AI%" echo foreach ($item in $scanList) {
>> "%PS_AI%" echo   $idx++; Update-AiPct ([math]::Min(10 + [math]::Round(($idx / $count) * 40), 50))
>> "%PS_AI%" echo   $p = $item.Port; $tcp = New-Object System.Net.Sockets.TcpClient; $sw = [System.Diagnostics.Stopwatch]::StartNew(); $iar = $tcp.BeginConnect($target, $p, $null, $null)
>> "%PS_AI%" echo   if ($iar.AsyncWaitHandle.WaitOne(350, $false) -and $tcp.Connected) { try { $tcp.EndConnect($iar); $sw.Stop(); $tcp.Close(); $activeEndpoints.Add([PSCustomObject]@{ Port = $p; Engine = $item.Engine; TcpMs = [math]::Round($sw.Elapsed.TotalMilliseconds, 2) }) } catch { $tcp.Close() } } else { $tcp.Close() }
>> "%PS_AI%" echo }
>> "%PS_AI%" echo Update-AiPct 55
>> "%PS_AI%" echo $probeResults = New-Object System.Collections.Generic.List[object]
>> "%PS_AI%" echo $epIdx = 0; $epTotal = [math]::Max($activeEndpoints.Count, 1)
>> "%PS_AI%" echo foreach ($ep in $activeEndpoints) {
>> "%PS_AI%" echo   $epIdx++; Update-AiPct ([math]::Min(60 + [math]::Round(($epIdx / $epTotal) * 35), 95))
>> "%PS_AI%" echo   $baseUrl = 'http://' + $target + ':' + $ep.Port; $models = @(); $apiMs = 'N/A'; $ttftMs = 'N/A'; $probeModel = 'None'
>> "%PS_AI%" echo   try { $swApi = [System.Diagnostics.Stopwatch]::StartNew(); $resp = Invoke-RestMethod -Uri ($baseUrl + '/v1/models') -Method Get -TimeoutSec 3 -ErrorAction Stop; $swApi.Stop(); $apiMs = ([math]::Round($swApi.Elapsed.TotalMilliseconds, 1)).ToString() + ' ms'; if ($resp.data) { $models = @($resp.data ^| ForEach-Object { $_.id }) } } catch { try { $swApi2 = [System.Diagnostics.Stopwatch]::StartNew(); $resp2 = Invoke-RestMethod -Uri ($baseUrl + '/api/tags') -Method Get -TimeoutSec 3 -ErrorAction Stop; $swApi2.Stop(); $apiMs = ([math]::Round($swApi2.Elapsed.TotalMilliseconds, 1)).ToString() + ' ms'; if ($resp2.models) { $models = @($resp2.models ^| ForEach-Object { $_.name }) } } catch {} }
>> "%PS_AI%" echo   if ($models.Count -gt 0) { $probeModel = $models[0]; try { $body = (@{ model = $probeModel; messages = @(@{ role = 'user'; content = 'hi' }); max_tokens = 1; stream = $false } ^| ConvertTo-Json -Depth 4 -Compress); $swInf = [System.Diagnostics.Stopwatch]::StartNew(); $null = Invoke-RestMethod -Uri ($baseUrl + '/v1/chat/completions') -Method Post -ContentType 'application/json' -Body $body -TimeoutSec 12 -ErrorAction Stop; $swInf.Stop(); $ttftMs = ([math]::Round($swInf.Elapsed.TotalMilliseconds, 1)).ToString() + ' ms' } catch { $ttftMs = 'Busy / Unsupported' } }
>> "%PS_AI%" echo   $probeResults.Add([PSCustomObject]@{ Port = $ep.Port; Engine = $ep.Engine; TcpMs = ($ep.TcpMs.ToString() + ' ms'); ApiMs = $apiMs; TtftMs = $ttftMs; AllModels = ($models -join ', ') })
>> "%PS_AI%" echo }
>> "%PS_AI%" echo Update-AiPct 100; Write-Host ''; Write-Host ''
>> "%PS_AI%" echo Write-Host ($cSub + '--- Local AI Endpoint Audit (' + $target + ') ---' + $cRst); Write-Host ''
>> "%PS_AI%" echo if ($probeResults.Count -eq 0) { Write-Host ($cRed + '[!] No active Local AI API endpoints responded on ' + $target + $cRst) } else { foreach ($r in $probeResults) { Write-Host ($cSub + 'Service      : ' + $cCyn + $r.Engine + ' (Port ' + $r.Port + ')' + $cRst); Write-Host ($cSub + 'TCP Handshake: ' + $cGrn + $r.TcpMs + $cSub + '  ^|  Models API: ' + $cGrn + $r.ApiMs + $cSub + '  ^|  1-Token TTFT: ' + $cYel + $r.TtftMs + $cRst); $mList = if ($r.AllModels) { $r.AllModels } else { 'No models currently loaded in VRAM' }; Write-Host ($cSub + 'Loaded Models: ' + $cPur + $mList + $cRst); Write-Host '' } }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_AI%"
if exist "%PS_AI%" del /f /q "%PS_AI%" >nul 2>&1
set "NOVANET_AI_HOST="
set "NOVANET_AI_PORT="
echo.
echo %C_SUBHDR%--- Options ---%C_RESET%
echo.
echo %C_PURPLE%[R] Re-run Probe on Same Target%C_RESET%
echo %C_PURPLE%[C] Change Target Host / Port%C_RESET%
echo %C_PINK%[B] Back to main menu%C_RESET%
echo.
<nul set /p "=%C_INPUT%Press [R/C/B]: "
choice /c RCB /n >nul
set "AI_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%AI_RC%"=="3" goto MENU
if "%AI_RC%"=="2" goto AI_LATENCY
set "NOVANET_AI_HOST=!AI_HOST!"
set "NOVANET_AI_PORT=!AI_PORT!"
cls
echo %C_HEADER%=== [7] LOCAL AI API LATENCY ^& TTFT PROBE ===%C_RESET%
echo.
goto AI_RERUN_DIRECT

:: ============================================================================
:: [8] LAN LINK SPEED & PEER-TO-PEER THROUGHPUT TEST
:: ============================================================================
:LAN_LINKSPEED
cls
echo %C_HEADER%=== [8] LAN LINK SPEED ^& PEER THROUGHPUT ===%C_RESET%
echo.
call :DOT_ANIM "Auditing physical NIC link negotiation speeds" 2
set "PS_NIC=%TEMP%\novanet_nic_%RANDOM%.ps1"
> "%PS_NIC%" echo $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cRst = '%C_RESET%'
>> "%PS_NIC%" echo Write-Host ($cSub + '--- Negotiated NIC Link Speeds ---' + $cRst)
>> "%PS_NIC%" echo Write-Host ''
>> "%PS_NIC%" echo $nics = @(Get-NetAdapter -ErrorAction SilentlyContinue ^| Where-Object { $_.InterfaceDescription -notlike '*Loopback*' })
>> "%PS_NIC%" echo if ($nics.Count -eq 0) {
>> "%PS_NIC%" echo   Write-Host ($cPur + 'No physical or virtual network adapters found' + $cRst)
>> "%PS_NIC%" echo } else {
>> "%PS_NIC%" echo   Write-Host ($cSub + ('{0,-22} {1,-14} {2,-16} {3}' -f 'Interface','Status','LinkSpeed','AdapterDescription') + $cRst)
>> "%PS_NIC%" echo   foreach ($n in $nics) {
>> "%PS_NIC%" echo     $spd = if ($n.LinkSpeed) { $n.LinkSpeed } else { 'N/A' }
>> "%PS_NIC%" echo     $stCol = if ($n.Status -eq 'Up') { $cGrn } else { $cOrg }
>> "%PS_NIC%" echo     $spdCol = $cGrn
>> "%PS_NIC%" echo     if ($n.Status -ne 'Up') { $spdCol = $cPur }
>> "%PS_NIC%" echo     elseif ($spd -match '^(\d+(\.\d+)?)\s*Mbps' -and [double]$matches[1] -le 100) { $spdCol = $cRed }
>> "%PS_NIC%" echo     elseif ($spd -match '^(\d+(\.\d+)?)\s*Mbps') { $spdCol = $cOrg }
>> "%PS_NIC%" echo     $desc = if ($n.InterfaceDescription.Length -gt 38) { $n.InterfaceDescription.Substring(0,38) } else { $n.InterfaceDescription }
>> "%PS_NIC%" echo     Write-Host ($cCyn + ('{0,-22} ' -f $n.Name) + $stCol + ('{0,-14} ' -f $n.Status) + $spdCol + ('{0,-16} ' -f $spd) + $cPur + $desc + $cRst)
>> "%PS_NIC%" echo   }
>> "%PS_NIC%" echo }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_NIC%"
if exist "%PS_NIC%" del /f /q "%PS_NIC%" >nul 2>&1

:LAN_ACTIONS
echo.
echo %C_SUBHDR%--- LAN Throughput ^& Jitter Tools ---%C_RESET%
echo.
echo %C_PURPLE%[S] Peer-to-Peer LAN Speed Test - SENDER   (Stream 64 MB to Peer NovaNET)%C_RESET%
echo %C_PURPLE%[L] Peer-to-Peer LAN Speed Test - RECEIVER (Listen on Port 52010 for Peer)%C_RESET%
echo %C_PURPLE%[J] Quick LAN Jitter ^& Ping Burst (20 packets to any LAN IP)%C_RESET%
echo %C_PURPLE%[R] Refresh NIC Link Speeds%C_RESET%
echo %C_PINK%[B] Back to main menu%C_RESET%
echo.
<nul set /p "=%C_INPUT%Press [S/L/J/R/B]: "
choice /c SLJRB /n >nul
set "LAN_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%LAN_RC%"=="5" goto MENU
if "%LAN_RC%"=="4" goto LAN_LINKSPEED
if "%LAN_RC%"=="3" goto LAN_JITTER
if "%LAN_RC%"=="2" goto LAN_LISTEN
if "%LAN_RC%"=="1" goto LAN_SEND
goto LAN_ACTIONS

:LAN_LISTEN
echo.
echo.
echo %C_SUBHDR%--- NovaNET LAN Receiver Mode (TCP Port 52010) ---%C_RESET%
echo %C_PURPLE%Waiting up to 45 seconds for incoming peer stream on port 52010...%C_RESET%
echo.
set "PS_RX=%TEMP%\novanet_rx_%RANDOM%.ps1"
> "%PS_RX%" echo $esc = '%ESC%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cRst = '%C_RESET%'
>> "%PS_RX%" echo $listener = $null
>> "%PS_RX%" echo try {
>> "%PS_RX%" echo   $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Any, 52010)
>> "%PS_RX%" echo   $listener.Start()
>> "%PS_RX%" echo   $ar = $listener.BeginAcceptTcpClient($null, $null)
>> "%PS_RX%" echo   for ($s = 0; $s -lt 450; $s++) {
>> "%PS_RX%" echo     if ($ar.IsCompleted) { break }
>> "%PS_RX%" echo     $pct = [math]::Round(($s / 450) * 100)
>> "%PS_RX%" echo     $pCol = if ($pct -ge 91) { $cGrn } elseif ($pct -ge 34) { $cOrg } else { $cRed }
>> "%PS_RX%" echo     [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Listening for LAN peer stream on port 52010 ' + $pCol + '[' + $pct + '%%]' + $cRst)
>> "%PS_RX%" echo     Start-Sleep -Milliseconds 100
>> "%PS_RX%" echo   }
>> "%PS_RX%" echo   if (-not $ar.IsCompleted) {
>> "%PS_RX%" echo     [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Listening for LAN peer stream on port 52010 ' + $cRed + '[TIMEOUT]' + $cRst)
>> "%PS_RX%" echo     Write-Host ''; Write-Host ''
>> "%PS_RX%" echo     Write-Host ($cOrg + '[i] No peer connected within 45 seconds. Ensure firewall allows TCP 52010.' + $cRst)
>> "%PS_RX%" echo   } else {
>> "%PS_RX%" echo     $client = $listener.EndAcceptTcpClient($ar)
>> "%PS_RX%" echo     $remote = $client.Client.RemoteEndPoint.ToString()
>> "%PS_RX%" echo     $stream = $client.GetStream()
>> "%PS_RX%" echo     $buf = New-Object byte[] 65536; [int64]$total = 0
>> "%PS_RX%" echo     $sw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_RX%" echo     while (($read = $stream.Read($buf, 0, $buf.Length)) -gt 0) {
>> "%PS_RX%" echo       $total += $read
>> "%PS_RX%" echo       $rxPct = [math]::Min([math]::Round(($total / 67108864) * 100), 99)
>> "%PS_RX%" echo       $pCol = if ($rxPct -ge 91) { $cGrn } elseif ($rxPct -ge 34) { $cOrg } else { $cRed }
>> "%PS_RX%" echo       [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Receiving LAN stream from ' + $cCyn + $remote + ' ' + $pCol + '[' + $rxPct + '%%]' + $cRst)
>> "%PS_RX%" echo     }
>> "%PS_RX%" echo     $sw.Stop(); $client.Close()
>> "%PS_RX%" echo     [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Receiving LAN stream from ' + $cCyn + $remote + ' ' + $cGrn + '[100%%]' + $cRst)
>> "%PS_RX%" echo     Write-Host ''; Write-Host ''
>> "%PS_RX%" echo     $sec = [math]::Max($sw.Elapsed.TotalSeconds, 0.001)
>> "%PS_RX%" echo     $mbps = [math]::Round((($total * 8) / 1e6) / $sec, 2)
>> "%PS_RX%" echo     $mbs  = [math]::Round(($total / 1MB) / $sec, 2)
>> "%PS_RX%" echo     Write-Host ($cGrn + '[:D] Received ' + [math]::Round($total / 1MB, 1) + ' MB in ' + [math]::Round($sec, 2) + 's  -^>  ' + $mbps + ' Mbps (' + $mbs + ' MB/s)' + $cRst)
>> "%PS_RX%" echo   }
>> "%PS_RX%" echo } catch {
>> "%PS_RX%" echo   Write-Host ''; Write-Host ($cRed + '[!] Receiver error: ' + $_.Exception.Message + $cRst)
>> "%PS_RX%" echo } finally { if ($listener) { $listener.Stop() } }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_RX%"
if exist "%PS_RX%" del /f /q "%PS_RX%" >nul 2>&1
goto LAN_ACTIONS

:LAN_SEND
echo.
echo.
:LAN_SEND_PROMPT
<nul set /p "=%C_INPUT%Enter Peer PC IPv4 address (running NovaNET Receiver, or B to cancel): "
set "PEER_IP="
set /p "PEER_IP="
<nul set /p "=%C_RESET%"
if defined PEER_IP set "PEER_IP=!PEER_IP:"=!"
if /I "!PEER_IP!"=="B" goto LAN_ACTIONS
if "!PEER_IP!"=="" (
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Peer IP cannot be empty.%C_RESET%"
  goto LAN_SEND_PROMPT
)
set "NOVANET_PEER_IP=!PEER_IP!"
echo.
set "PS_TX=%TEMP%\novanet_tx_%RANDOM%.ps1"
> "%PS_TX%" echo $esc = '%ESC%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cRst = '%C_RESET%'
>> "%PS_TX%" echo $peer = $env:NOVANET_PEER_IP.Trim()
>> "%PS_TX%" echo $tcp = New-Object System.Net.Sockets.TcpClient
>> "%PS_TX%" echo try {
>> "%PS_TX%" echo   $iar = $tcp.BeginConnect($peer, 52010, $null, $null)
>> "%PS_TX%" echo   if (-not ($iar.AsyncWaitHandle.WaitOne(3000, $false) -and $tcp.Connected)) { throw 'Could not connect to peer on port 52010 (start Receiver [L] on peer PC first).' }
>> "%PS_TX%" echo   $tcp.EndConnect($iar)
>> "%PS_TX%" echo   $stream = $tcp.GetStream()
>> "%PS_TX%" echo   $chunk = New-Object byte[] 65536
>> "%PS_TX%" echo   $totalChunks = 1024
>> "%PS_TX%" echo   $sw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_TX%" echo   for ($i = 1; $i -le $totalChunks; $i++) {
>> "%PS_TX%" echo     $stream.Write($chunk, 0, $chunk.Length)
>> "%PS_TX%" echo     if (($i %% 16) -eq 0 -or $i -eq $totalChunks) {
>> "%PS_TX%" echo       $pct = [math]::Round(($i / $totalChunks) * 100)
>> "%PS_TX%" echo       $pCol = if ($pct -ge 91) { $cGrn } elseif ($pct -ge 34) { $cOrg } else { $cRed }
>> "%PS_TX%" echo       [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Streaming 64 MB LAN payload to ' + $cCyn + $peer + ' ' + $pCol + '[' + $pct + '%%]' + $cRst)
>> "%PS_TX%" echo     }
>> "%PS_TX%" echo   }
>> "%PS_TX%" echo   $stream.Flush(); $sw.Stop(); $tcp.Close()
>> "%PS_TX%" echo   Write-Host ''; Write-Host ''
>> "%PS_TX%" echo   $sec = [math]::Max($sw.Elapsed.TotalSeconds, 0.001)
>> "%PS_TX%" echo   $mbps = [math]::Round(((67108864 * 8) / 1e6) / $sec, 2)
>> "%PS_TX%" echo   $mbs  = [math]::Round((64) / $sec, 2)
>> "%PS_TX%" echo   Write-Host ($cGrn + '[:D] LAN Throughput to ' + $peer + ' : ' + $mbps + ' Mbps (' + $mbs + ' MB/s) in ' + [math]::Round($sec, 2) + 's' + $cRst)
>> "%PS_TX%" echo } catch {
>> "%PS_TX%" echo   $tcp.Close()
>> "%PS_TX%" echo   Write-Host ($cRed + '[!] ' + $_.Exception.Message + $cRst)
>> "%PS_TX%" echo }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_TX%"
if exist "%PS_TX%" del /f /q "%PS_TX%" >nul 2>&1
set "NOVANET_PEER_IP="
goto LAN_ACTIONS

:LAN_JITTER
echo.
echo.
:LAN_JIT_PROMPT
<nul set /p "=%C_INPUT%Enter LAN Peer IP or Gateway to test jitter (or B to cancel): "
set "JIT_IP="
set /p "JIT_IP="
<nul set /p "=%C_RESET%"
if defined JIT_IP set "JIT_IP=!JIT_IP:"=!"
if /I "!JIT_IP!"=="B" goto LAN_ACTIONS
if "!JIT_IP!"=="" (
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Target IP cannot be empty.%C_RESET%"
  goto LAN_JIT_PROMPT
)
set "NOVANET_JIT_IP=!JIT_IP!"
echo.
set "PS_JIT=%TEMP%\novanet_jit_%RANDOM%.ps1"
> "%PS_JIT%" echo $esc = '%ESC%'; $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cRst = '%C_RESET%'
>> "%PS_JIT%" echo $target = $env:NOVANET_JIT_IP.Trim()
>> "%PS_JIT%" echo $p = New-Object System.Net.NetworkInformation.Ping
>> "%PS_JIT%" echo $rtts = New-Object System.Collections.Generic.List[double]
>> "%PS_JIT%" echo $lost = 0
>> "%PS_JIT%" echo for ($i = 1; $i -le 20; $i++) {
>> "%PS_JIT%" echo   $pct = [math]::Round(($i / 20) * 100)
>> "%PS_JIT%" echo   $pCol = if ($pct -ge 91) { $cGrn } elseif ($pct -ge 34) { $cOrg } else { $cRed }
>> "%PS_JIT%" echo   [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Running 20-packet LAN jitter burst against ' + $cCyn + $target + ' ' + $pCol + '[' + $pct + '%%]' + $cRst)
>> "%PS_JIT%" echo   try { $res = $p.Send($target, 1000); if ($res.Status -eq 'Success') { $rtts.Add([double]$res.RoundtripTime) } else { $lost++ } } catch { $lost++ }
>> "%PS_JIT%" echo   Start-Sleep -Milliseconds 40
>> "%PS_JIT%" echo }
>> "%PS_JIT%" echo Write-Host ''; Write-Host ''
>> "%PS_JIT%" echo if ($rtts.Count -eq 0) {
>> "%PS_JIT%" echo   Write-Host ($cRed + '[!] 100%% packet loss - ' + $target + ' did not respond to ICMP echo.' + $cRst)
>> "%PS_JIT%" echo } else {
>> "%PS_JIT%" echo   $avg = [math]::Round((($rtts ^| Measure-Object -Average).Average), 2)
>> "%PS_JIT%" echo   $min = [math]::Round((($rtts ^| Measure-Object -Minimum).Minimum), 2)
>> "%PS_JIT%" echo   $max = [math]::Round((($rtts ^| Measure-Object -Maximum).Maximum), 2)
>> "%PS_JIT%" echo   $diffs = @(); for ($k = 1; $k -lt $rtts.Count; $k++) { $diffs += [math]::Abs($rtts[$k] - $rtts[$k-1]) }
>> "%PS_JIT%" echo   $jitter = if ($diffs.Count -gt 0) { [math]::Round((($diffs ^| Measure-Object -Average).Average), 2) } else { 0 }
>> "%PS_JIT%" echo   $lossPct = [math]::Round(($lost / 20) * 100, 1)
>> "%PS_JIT%" echo   Write-Host ($cSub + 'Min / Avg / Max : ' + $cGrn + $min + ' ms / ' + $avg + ' ms / ' + $max + ' ms' + $cRst)
>> "%PS_JIT%" echo   Write-Host ($cSub + 'Jitter / Loss   : ' + $cCyn + $jitter + ' ms' + $cSub + '  ^|  ' + $cPur + $lossPct + '%% packet loss' + $cRst)
>> "%PS_JIT%" echo }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_JIT%"
if exist "%PS_JIT%" del /f /q "%PS_JIT%" >nul 2>&1
set "NOVANET_JIT_IP="
goto LAN_ACTIONS

:: ============================================================================
:: [9] PORT SEARCH, PORT SWEEPER & FIREWALL PORT CONTROL (ADVANCED)
:: ============================================================================
:PORT_SEARCH
cls
echo %C_RED_DARK%=== [9] NovaNET FIREWALL ^& PORT CONFIGURATION CONSOLE ===%C_RESET%
echo.
call :DOT_ANIM "Scanning active listening ports" 2
echo %C_SUBHDR%--- Active Listening / Open Ports on This Device ---%C_RESET%
echo.
set "PS_PORT=%TEMP%\novanet_port_%RANDOM%.ps1"
> "%PS_PORT%" echo $cHdr = '%C_SUBHDR%'; $cBody = '%C_PURPLE%'; $cDarkRed = '%C_RED_DARK%'; $cYel = '%C_YELLOW%'; $cGrn = '%C_GREEN%'; $cRed = '%C_RED_BRIGHT%'; $cRst = '%C_RESET%'
>> "%PS_PORT%" echo $localDevName = if ($env:COMPUTERNAME) { $env:COMPUTERNAME } else { [System.Net.Dns]::GetHostName() }
>> "%PS_PORT%" echo function Format-LocalAddr { param([string]$rawAddr)
>> "%PS_PORT%" echo   if ($rawAddr -eq '::') { $val = 'null' }
>> "%PS_PORT%" echo   elseif ($rawAddr -like '192.168.0.*') { $val = $localDevName }
>> "%PS_PORT%" echo   else { $val = $rawAddr }
>> "%PS_PORT%" echo   if ($val.Length -gt 15) { $val = $val.Substring(0,15) }
>> "%PS_PORT%" echo   return $val
>> "%PS_PORT%" echo }
>> "%PS_PORT%" echo $mistPorts = @{}
>> "%PS_PORT%" echo $fwRules = @(Get-NetFirewallRule -ErrorAction SilentlyContinue ^| Where-Object { $_.Name -like 'NovaNET_Open_*' -or $_.Name -like 'NovaNET_Closed_*' -or $_.DisplayName -like 'NovaNET_Open_*' -or $_.DisplayName -like 'NovaNET_Closed_*' })
>> "%PS_PORT%" echo foreach ($fw in $fwRules) {
>> "%PS_PORT%" echo   $rTitle = if ($fw.DisplayName) { $fw.DisplayName } else { $fw.Name }
>> "%PS_PORT%" echo   if ($rTitle -match '^NovaNET_(Open^|Closed)_(TCP^|UDP)_(\d+)$') {
>> "%PS_PORT%" echo     $pNum = [int]$matches[3]; $pState = $matches[1]
>> "%PS_PORT%" echo     if (-not $mistPorts.ContainsKey($pNum) -or $pState -eq 'Open') { $mistPorts[$pNum] = $pState }
>> "%PS_PORT%" echo   } else {
>> "%PS_PORT%" echo     $pf = $fw ^| Get-NetFirewallPortFilter -ErrorAction SilentlyContinue
>> "%PS_PORT%" echo     if ($pf -and $pf.LocalPort -match '^\d+$') {
>> "%PS_PORT%" echo       $pState = if ($rTitle -like 'NovaNET_Closed_*' -or $fw.Action -eq 'Block') { 'Closed' } else { 'Open' }
>> "%PS_PORT%" echo       $mistPorts[[int]$pf.LocalPort] = $pState
>> "%PS_PORT%" echo     }
>> "%PS_PORT%" echo   }
>> "%PS_PORT%" echo }
>> "%PS_PORT%" echo $displayRows = New-Object System.Collections.Generic.List[object]
>> "%PS_PORT%" echo $seenPorts = @{}
>> "%PS_PORT%" echo $allConns = @(Get-NetTCPConnection -ErrorAction SilentlyContinue ^| Where-Object { $_.State -eq 'Listen' -or $_.State -eq 'Established' -or $_.State -eq 'Closed' })
>> "%PS_PORT%" echo $mistConns = @($allConns ^| Where-Object { $mistPorts.ContainsKey([int]$_.LocalPort) })
>> "%PS_PORT%" echo $otherConns = @($allConns ^| Where-Object { -not $mistPorts.ContainsKey([int]$_.LocalPort) } ^| Sort-Object { [int]$_.LocalPort } ^| Select-Object -First 35)
>> "%PS_PORT%" echo foreach ($r in (@($mistConns + $otherConns))) {
>> "%PS_PORT%" echo   $pInt = [int]$r.LocalPort
>> "%PS_PORT%" echo   $seenPorts[$pInt] = $true
>> "%PS_PORT%" echo   $isMist = $mistPorts.ContainsKey($pInt)
>> "%PS_PORT%" echo   $procName = 'N/A'
>> "%PS_PORT%" echo   if ($isMist) { $procName = 'NovaNET Firewall Config' }
>> "%PS_PORT%" echo   else { try { $pObj = Get-Process -Id $r.OwningProcess -ErrorAction SilentlyContinue; if ($pObj) { $procName = $pObj.ProcessName } } catch {} }
>> "%PS_PORT%" echo   $stStr = $r.State.ToString()
>> "%PS_PORT%" echo   $displayRows.Add([PSCustomObject]@{
>> "%PS_PORT%" echo     Port = $pInt
>> "%PS_PORT%" echo     Addr = (Format-LocalAddr $r.LocalAddress)
>> "%PS_PORT%" echo     State = $stStr
>> "%PS_PORT%" echo     PID = $r.OwningProcess
>> "%PS_PORT%" echo     Process = $procName
>> "%PS_PORT%" echo     IsMist = $isMist
>> "%PS_PORT%" echo   })
>> "%PS_PORT%" echo }
>> "%PS_PORT%" echo foreach ($mp in $mistPorts.Keys) {
>> "%PS_PORT%" echo   $pInt = [int]$mp
>> "%PS_PORT%" echo   if (-not $seenPorts.ContainsKey($pInt)) {
>> "%PS_PORT%" echo     $stLabel = if ($mistPorts[$mp] -eq 'Closed') { 'Rule Closed' } else { 'Rule Open' }
>> "%PS_PORT%" echo     $displayRows.Add([PSCustomObject]@{
>> "%PS_PORT%" echo       Port = $pInt
>> "%PS_PORT%" echo       Addr = (Format-LocalAddr $localDevName)
>> "%PS_PORT%" echo       State = $stLabel
>> "%PS_PORT%" echo       PID = '-'
>> "%PS_PORT%" echo       Process = 'NovaNET Firewall Config'
>> "%PS_PORT%" echo       IsMist = $true
>> "%PS_PORT%" echo     })
>> "%PS_PORT%" echo   }
>> "%PS_PORT%" echo }
>> "%PS_PORT%" echo if ($displayRows.Count -eq 0) {
>> "%PS_PORT%" echo   Write-Host ($cBody + 'No matching TCP socket states found' + $cRst)
>> "%PS_PORT%" echo } else {
>> "%PS_PORT%" echo   Write-Host ($cHdr + ('{0,-16} {1,-8} {2,-14} {3,-8} {4}' -f 'LocalAddress','Port','State','PID','Process') + $cRst)
>> "%PS_PORT%" echo   foreach ($row in ($displayRows ^| Sort-Object Port)) {
>> "%PS_PORT%" echo     $rowCol = if ($row.IsMist) { $cDarkRed } else { $cBody }
>> "%PS_PORT%" echo     $stCol = if ($row.State -eq 'Listen') { $cYel } elseif ($row.State -eq 'Established' -or $row.State -eq 'Rule Open') { $cGrn } else { $cRed }
>> "%PS_PORT%" echo     Write-Host ($rowCol + ('{0,-16} {1,-8} ' -f $row.Addr, $row.Port) + $stCol + ('{0,-14}' -f $row.State) + $rowCol + (' {0,-8} {1}' -f $row.PID, $row.Process) + $cRst)
>> "%PS_PORT%" echo   }
>> "%PS_PORT%" echo }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_PORT%"
if exist "%PS_PORT%" del /f /q "%PS_PORT%" >nul 2>&1

:PORT_ACTIONS_MENU
echo.
echo %C_SUBHDR%--- Firewall Actions ---%C_RESET%
echo.
echo %C_PURPLE%[S] Port Sweeper (Async TCP port scan on local/remote IP or host)%C_RESET%
echo %C_PURPLE%[O] Open a port in Windows Firewall (Inbound TCP/UDP)%C_RESET%
echo %C_PURPLE%[C] Close/block a port in Windows Firewall (Inbound TCP/UDP)%C_RESET%
echo %C_PURPLE%[D] Delete NovaNET Firewall Rule(s)%C_RESET%
echo %C_PURPLE%[R] Refresh open ports list%C_RESET%
echo %C_PINK%[B] Back to main menu%C_RESET%
echo.

:PORT_PROMPT
<nul set /p "=%C_INPUT%Press [S/O/C/D/R/B]: "
choice /c SOCDRB /n >nul
set "P_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%P_RC%"=="6" goto MENU
if "%P_RC%"=="5" goto PORT_SEARCH
if "%P_RC%"=="4" goto PORT_DELETE
if "%P_RC%"=="3" goto PORT_CLOSE
if "%P_RC%"=="2" goto PORT_OPEN
if "%P_RC%"=="1" goto PORT_SWEEP
goto PORT_PROMPT

:PORT_SWEEP
echo.
echo.
echo %C_SUBHDR%--- Async TCP Port Sweeper ---%C_RESET%
echo.
:PORT_SWEEP_TARGET
<nul set /p "=%C_INPUT%Enter target IP or hostname (default 127.0.0.1, or B to cancel): "
set "SW_TARGET="
set /p "SW_TARGET="
<nul set /p "=%C_RESET%"
if defined SW_TARGET set "SW_TARGET=!SW_TARGET:"=!"
if /I "!SW_TARGET!"=="B" goto PORT_ACTIONS_MENU
if "!SW_TARGET!"=="" set "SW_TARGET=127.0.0.1"
if "!SW_TARGET!" neq "!SW_TARGET: =!" (
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Target cannot contain spaces. Enter a valid IP or hostname.%C_RESET%"
  goto PORT_SWEEP_TARGET
)

echo.
echo %C_PURPLE%[1] Quick Service Sweep (25 common ports + closed/open status)%C_RESET%
echo %C_PURPLE%[2] Custom Port Range   (e.g. 1-1024, max 2000 ports per sweep)%C_RESET%
echo %C_PINK%[B] Cancel%C_RESET%
echo.
<nul set /p "=%C_INPUT%Press [1/2/B]: "
choice /c 12B /n >nul
set "SW_MODE_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%SW_MODE_RC%"=="3" goto PORT_ACTIONS_MENU
set "SW_MODE=%SW_MODE_RC%"

set "SW_RANGE=1-1024"
if "%SW_MODE%"=="2" (
  echo.
  :PORT_SWEEP_RANGE
  <nul set /p "=%C_INPUT%Enter port range START-END (default 1-1024, or B to cancel): "
  set "SW_RANGE="
  set /p "SW_RANGE="
  <nul set /p "=%C_RESET%"
  if defined SW_RANGE set "SW_RANGE=!SW_RANGE:"=!"
  if /I "!SW_RANGE!"=="B" goto PORT_ACTIONS_MENU
  if "!SW_RANGE!"=="" set "SW_RANGE=1-1024"
)

set "NOVANET_SW_TARGET=!SW_TARGET!"
set "NOVANET_SW_MODE=!SW_MODE!"
set "NOVANET_SW_RANGE=!SW_RANGE!"
echo.
echo.

set "PS_SWEEP=%TEMP%\novanet_sweep_%RANDOM%.ps1"
> "%PS_SWEEP%" echo $esc = '%ESC%'; $cHdr = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cRst = '%C_RESET%'
>> "%PS_SWEEP%" echo $target = $env:NOVANET_SW_TARGET.Trim()
>> "%PS_SWEEP%" echo $mode = $env:NOVANET_SW_MODE.Trim()
>> "%PS_SWEEP%" echo $rangeRaw = $env:NOVANET_SW_RANGE.Trim()
>> "%PS_SWEEP%" echo $svcMap = @{ 21='FTP'; 22='SSH'; 23='Telnet'; 25='SMTP'; 53='DNS'; 80='HTTP'; 110='POP3'; 135='MS-RPC'; 139='NetBIOS'; 143='IMAP'; 443='HTTPS'; 445='SMB'; 587='SMTP-TLS'; 993='IMAPS'; 995='POP3S'; 1234='LM Studio'; 1433='MSSQL'; 3000='Open WebUI'; 3306='MySQL'; 3389='RDP'; 5432='PostgreSQL'; 5900='VNC'; 8000='vLLM'; 8080='HTTP-Alt/llama'; 8188='ComfyUI'; 8443='HTTPS-Alt'; 9931='llama-server'; 11434='Ollama'; 25565='Minecraft'; 27015='Steam/Source'; 27017='MongoDB' }
>> "%PS_SWEEP%" echo $ports = @()
>> "%PS_SWEEP%" echo if ($mode -eq '1') {
>> "%PS_SWEEP%" echo   $ports = @($svcMap.Keys ^| Sort-Object)
>> "%PS_SWEEP%" echo } else {
>> "%PS_SWEEP%" echo   if ($rangeRaw -notmatch '^(\d+)-(\d+)$') { exit 2 }
>> "%PS_SWEEP%" echo   $pStart = [int]$matches[1]; $pEnd = [int]$matches[2]
>> "%PS_SWEEP%" echo   if ($pStart -lt 1 -or $pEnd -gt 65535 -or $pStart -gt $pEnd -or ($pEnd - $pStart) -gt 2000) { exit 2 }
>> "%PS_SWEEP%" echo   $ports = $pStart..$pEnd
>> "%PS_SWEEP%" echo }
>> "%PS_SWEEP%" echo $resolvedIp = $null
>> "%PS_SWEEP%" echo try {
>> "%PS_SWEEP%" echo   $ipObj = $null
>> "%PS_SWEEP%" echo   if ([System.Net.IPAddress]::TryParse($target, [ref]$ipObj)) { $resolvedIp = $ipObj.IPAddressToString }
>> "%PS_SWEEP%" echo   else { $ips = [System.Net.Dns]::GetHostAddresses($target) ^| Where-Object { $_.AddressFamily -eq 'InterNetwork' }; if ($ips) { $resolvedIp = $ips[0].IPAddressToString } }
>> "%PS_SWEEP%" echo } catch {}
>> "%PS_SWEEP%" echo if (-not $resolvedIp) { exit 3 }
>> "%PS_SWEEP%" echo $results = New-Object System.Collections.Generic.List[object]
>> "%PS_SWEEP%" echo $batchSize = 64; $total = $ports.Count; $done = 0
>> "%PS_SWEEP%" echo for ($i = 0; $i -lt $total; $i += $batchSize) {
>> "%PS_SWEEP%" echo   $endIdx = [math]::Min($i + $batchSize - 1, $total - 1)
>> "%PS_SWEEP%" echo   $batch = $ports[$i..$endIdx]
>> "%PS_SWEEP%" echo   $tasks = foreach ($p in $batch) {
>> "%PS_SWEEP%" echo     $tcp = New-Object System.Net.Sockets.TcpClient
>> "%PS_SWEEP%" echo     $sw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_SWEEP%" echo     $iar = $tcp.BeginConnect($resolvedIp, $p, $null, $null)
>> "%PS_SWEEP%" echo     [PSCustomObject]@{ Port = $p; Client = $tcp; Handle = $iar; Timer = $sw }
>> "%PS_SWEEP%" echo   }
>> "%PS_SWEEP%" echo   $pct = [math]::Round(($done / $total) * 100)
>> "%PS_SWEEP%" echo   $pCol = if ($pct -ge 91) { $cGrn } elseif ($pct -ge 34) { $cOrg } else { $cRed }
>> "%PS_SWEEP%" echo   [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Sweeping ' + $cCyn + $target + ' (' + $resolvedIp + ') ' + $pCol + '[' + $pct + '%%]' + $cRst)
>> "%PS_SWEEP%" echo   Start-Sleep -Milliseconds 250
>> "%PS_SWEEP%" echo   foreach ($t in $tasks) {
>> "%PS_SWEEP%" echo     $isOpen = $false
>> "%PS_SWEEP%" echo     try {
>> "%PS_SWEEP%" echo       if ($t.Handle.IsCompleted -and $t.Client.Connected) {
>> "%PS_SWEEP%" echo         $t.Client.EndConnect($t.Handle)
>> "%PS_SWEEP%" echo         $t.Timer.Stop()
>> "%PS_SWEEP%" echo         $isOpen = $true
>> "%PS_SWEEP%" echo       }
>> "%PS_SWEEP%" echo     } catch {} finally { $t.Client.Close() }
>> "%PS_SWEEP%" echo     $svc = if ($svcMap.ContainsKey($t.Port)) { $svcMap[$t.Port] } else { 'Unknown / Custom' }
>> "%PS_SWEEP%" echo     if ($isOpen) {
>> "%PS_SWEEP%" echo       $results.Add([PSCustomObject]@{ Port = $t.Port; State = 'OPEN'; Service = $svc; Latency = ([math]::Round($t.Timer.Elapsed.TotalMilliseconds, 1)).ToString() + ' ms' })
>> "%PS_SWEEP%" echo     } elseif ($mode -eq '1') {
>> "%PS_SWEEP%" echo       $results.Add([PSCustomObject]@{ Port = $t.Port; State = 'CLOSED'; Service = $svc; Latency = '-' })
>> "%PS_SWEEP%" echo     }
>> "%PS_SWEEP%" echo   }
>> "%PS_SWEEP%" echo   $done += $batch.Count
>> "%PS_SWEEP%" echo }
>> "%PS_SWEEP%" echo [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Sweeping ' + $cCyn + $target + ' (' + $resolvedIp + ') ' + $cGrn + '[100%%]' + $cRst)
>> "%PS_SWEEP%" echo Write-Host ''; Write-Host ''
>> "%PS_SWEEP%" echo if ($results.Count -eq 0) {
>> "%PS_SWEEP%" echo   Write-Host ($cOrg + '[i] No open TCP ports detected on ' + $resolvedIp + ' in the scanned range.' + $cRst)
>> "%PS_SWEEP%" echo } else {
>> "%PS_SWEEP%" echo   Write-Host ($cHdr + ('{0,-10} {1,-10} {2,-18} {3}' -f 'Port','State','Service','ConnectTime') + $cRst)
>> "%PS_SWEEP%" echo   foreach ($o in ($results ^| Sort-Object Port)) {
>> "%PS_SWEEP%" echo     $stCol = if ($o.State -eq 'OPEN') { $cGrn } else { $cRed }
>> "%PS_SWEEP%" echo     Write-Host ($cPur + ('{0,-10} ' -f $o.Port) + $stCol + ('{0,-10} ' -f $o.State) + $cCyn + ('{0,-18} ' -f $o.Service) + $cPur + $o.Latency + $cRst)
>> "%PS_SWEEP%" echo   }
>> "%PS_SWEEP%" echo }

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SWEEP%"
set "SWEEP_RC=%ERRORLEVEL%"
if exist "%PS_SWEEP%" del /f /q "%PS_SWEEP%" >nul 2>&1
set "NOVANET_SW_TARGET="
set "NOVANET_SW_MODE="
set "NOVANET_SW_RANGE="

if "%SWEEP_RC%"=="2" (
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Invalid range. Use START-END between 1 and 65535 (max 2000 ports).%C_RESET%"
  goto PORT_SWEEP_RANGE
)
if "%SWEEP_RC%"=="3" (
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Could not resolve target IP/hostname. Please enter a valid address.%C_RESET%"
  goto PORT_SWEEP_TARGET
)

goto PORT_ACTIONS_MENU

:PORT_OPEN
echo.
echo.
:PORT_OPEN_NUM
<nul set /p "=%C_INPUT%Enter port number to OPEN (1-65535, or B to cancel): "
set "P_NUM="
set /p "P_NUM="
<nul set /p "=%C_RESET%"
if defined P_NUM set "P_NUM=!P_NUM:"=!"
if /I "!P_NUM!"=="B" goto PORT_ACTIONS_MENU

set "PORT_VALID=0"
if "!P_NUM!"=="" set "PORT_VALID=1"
if "!P_NUM!" neq "!P_NUM: =!" set "PORT_VALID=1"
if not "!P_NUM:~5,1!"=="" set "PORT_VALID=1"
if "!PORT_VALID!"=="0" for /f "delims=0123456789" %%N in ("!P_NUM!") do set "PORT_VALID=1"
if "!PORT_VALID!"=="0" (
  if !P_NUM! LSS 1 set "PORT_VALID=1"
  if !P_NUM! GTR 65535 set "PORT_VALID=1"
)
if not "!PORT_VALID!"=="0" (
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Invalid port. Enter an integer between 1 and 65535 (or B to cancel).%C_RESET%"
  goto PORT_OPEN_NUM
)

<nul set /p "=%C_INPUT%Protocol - Press [T] TCP, [U] UDP, or [B] Cancel: "
choice /c TUB /n >nul
set "PR_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%PR_RC%"=="3" goto PORT_ACTIONS_MENU
if "%PR_RC%"=="2" (set "P_PROTO=UDP") else (set "P_PROTO=TCP")

set "NOVANET_PORT_NUM=!P_NUM!"
set "NOVANET_PORT_PROTO=!P_PROTO!"
echo.
echo.
call :DOT_ANIM "Saving restore point and applying firewall rule" 2 "no_done"
call :CREATE_SNAPSHOT "Auto: Before Opening !P_PROTO! Port !P_NUM!"
if errorlevel 1 (
  call :DOT_ANIM_FAIL
  set "NOVANET_PORT_NUM="
  set "NOVANET_PORT_PROTO="
  set "ERR_RETURN_LABEL=MENU"
  goto SHOW_CMD_ERROR
)
set "PS_POPEN=%TEMP%\novanet_popen_%RANDOM%.ps1"
> "%PS_POPEN%" echo $ErrorActionPreference = 'Stop'
>> "%PS_POPEN%" echo $num = $env:NOVANET_PORT_NUM
>> "%PS_POPEN%" echo $proto = $env:NOVANET_PORT_PROTO
>> "%PS_POPEN%" echo $rOpen = "NovaNET_Open_${proto}_${num}"
>> "%PS_POPEN%" echo $rClosed = "NovaNET_Closed_${proto}_${num}"
>> "%PS_POPEN%" echo netsh advfirewall firewall delete rule name="$rClosed" ^| Out-Null
>> "%PS_POPEN%" echo netsh advfirewall firewall delete rule name="$rOpen" ^| Out-Null
>> "%PS_POPEN%" echo netsh advfirewall firewall add rule name="$rOpen" dir=in action=allow protocol=$proto localport=$num ^| Out-Null
>> "%PS_POPEN%" echo if ($LASTEXITCODE -ne 0) { exit 1 }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_POPEN%" >nul 2>&1
set "POPEN_RC=%ERRORLEVEL%"
if exist "%PS_POPEN%" del /f /q "%PS_POPEN%" >nul 2>&1
set "NOVANET_PORT_NUM="
set "NOVANET_PORT_PROTO="

if not "%POPEN_RC%"=="0" (
  call :DOT_ANIM_FAIL
  set "ERR_RETURN_LABEL=MENU"
  goto SHOW_CMD_ERROR
)
call :DOT_ANIM_FINISH
echo %C_GREEN%[:D] Opened !P_PROTO! port !P_NUM! and saved restore point%C_RESET%
echo.
echo %C_PINK%Press any key to refresh firewall config...%C_RESET%
pause >nul
goto PORT_SEARCH

:PORT_CLOSE
echo.
echo.
:PORT_CLOSE_NUM
<nul set /p "=%C_INPUT%Enter port number to CLOSE (1-65535, or B to cancel): "
set "P_NUM="
set /p "P_NUM="
<nul set /p "=%C_RESET%"
if defined P_NUM set "P_NUM=!P_NUM:"=!"
if /I "!P_NUM!"=="B" goto PORT_ACTIONS_MENU

set "PORT_VALID=0"
if "!P_NUM!"=="" set "PORT_VALID=1"
if "!P_NUM!" neq "!P_NUM: =!" set "PORT_VALID=1"
if not "!P_NUM:~5,1!"=="" set "PORT_VALID=1"
if "!PORT_VALID!"=="0" for /f "delims=0123456789" %%N in ("!P_NUM!") do set "PORT_VALID=1"
if "!PORT_VALID!"=="0" (
  if !P_NUM! LSS 1 set "PORT_VALID=1"
  if !P_NUM! GTR 65535 set "PORT_VALID=1"
)
if not "!PORT_VALID!"=="0" (
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Invalid port. Enter an integer between 1 and 65535 (or B to cancel).%C_RESET%"
  goto PORT_CLOSE_NUM
)

<nul set /p "=%C_INPUT%Protocol - Press [T] TCP, [U] UDP, or [B] Cancel: "
choice /c TUB /n >nul
set "PR_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%PR_RC%"=="3" goto PORT_ACTIONS_MENU
if "%PR_RC%"=="2" (set "P_PROTO=UDP") else (set "P_PROTO=TCP")

set "NOVANET_PORT_NUM=!P_NUM!"
set "NOVANET_PORT_PROTO=!P_PROTO!"
echo.
echo.
call :DOT_ANIM "Saving restore point and closing port in Windows Firewall" 2 "no_done"
call :CREATE_SNAPSHOT "Auto: Before Closing !P_PROTO! Port !P_NUM!"
if errorlevel 1 (
  call :DOT_ANIM_FAIL
  set "NOVANET_PORT_NUM="
  set "NOVANET_PORT_PROTO="
  set "ERR_RETURN_LABEL=MENU"
  goto SHOW_CMD_ERROR
)
set "PS_PCLOSE=%TEMP%\novanet_pclose_%RANDOM%.ps1"
> "%PS_PCLOSE%" echo $num = $env:NOVANET_PORT_NUM
>> "%PS_PCLOSE%" echo $proto = $env:NOVANET_PORT_PROTO
>> "%PS_PCLOSE%" echo $rOpen = "NovaNET_Open_${proto}_${num}"
>> "%PS_PCLOSE%" echo $rClosed = "NovaNET_Closed_${proto}_${num}"
>> "%PS_PCLOSE%" echo netsh advfirewall firewall delete rule name="$rOpen" ^| Out-Null
>> "%PS_PCLOSE%" echo netsh advfirewall firewall delete rule protocol=$proto localport=$num ^| Out-Null
>> "%PS_PCLOSE%" echo netsh advfirewall firewall add rule name="$rClosed" dir=in action=block protocol=$proto localport=$num ^| Out-Null
>> "%PS_PCLOSE%" echo if ($LASTEXITCODE -ne 0) { exit 1 }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_PCLOSE%" >nul 2>&1
set "PCLOSE_RC=%ERRORLEVEL%"
if exist "%PS_PCLOSE%" del /f /q "%PS_PCLOSE%" >nul 2>&1
set "NOVANET_PORT_NUM="
set "NOVANET_PORT_PROTO="

if not "%PCLOSE_RC%"=="0" (
  call :DOT_ANIM_FAIL
  set "ERR_RETURN_LABEL=MENU"
  goto SHOW_CMD_ERROR
)
call :DOT_ANIM_FINISH
echo %C_GREEN%[:D] Closed/blocked !P_PROTO! port !P_NUM! and saved restore point%C_RESET%
echo.
echo %C_PINK%Press any key to refresh firewall config...%C_RESET%
pause >nul
goto PORT_SEARCH

:PORT_DELETE
echo.
echo.
echo %C_SUBHDR%--- NovaNET Managed Firewall Rules ---%C_RESET%
echo.
set "PS_PLIST=%TEMP%\novanet_plist_%RANDOM%.ps1"
> "%PS_PLIST%" echo $cHdr = '%C_SUBHDR%'; $cBody = '%C_PURPLE%'; $cDarkRed = '%C_RED_DARK%'; $cGrn = '%C_GREEN%'; $cRed = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cRst = '%C_RESET%'
>> "%PS_PLIST%" echo $rules = @(Get-NetFirewallRule -ErrorAction SilentlyContinue ^| Where-Object { $_.DisplayName -like 'NovaNET_Open_*' -or $_.DisplayName -like 'NovaNET_Closed_*' -or $_.Name -like 'NovaNET_Open_*' -or $_.Name -like 'NovaNET_Closed_*' } ^| Sort-Object DisplayName)
>> "%PS_PLIST%" echo if ($rules.Count -eq 0) { Write-Host ($cYel + '[i] No NovaNET firewall rules found.' + $cRst); exit 2 }
>> "%PS_PLIST%" echo $idx = 1
>> "%PS_PLIST%" echo foreach ($fw in $rules) {
>> "%PS_PLIST%" echo   $rTitle = if ($fw.DisplayName) { $fw.DisplayName } else { $fw.Name }
>> "%PS_PLIST%" echo   $isClosed = ($rTitle -like 'NovaNET_Closed_*' -or $fw.Action -eq 'Block')
>> "%PS_PLIST%" echo   $stLabel = if ($isClosed) { 'Rule Closed' } else { 'Rule Open' }
>> "%PS_PLIST%" echo   $stCol = if ($isClosed) { $cRed } else { $cGrn }
>> "%PS_PLIST%" echo   Write-Host ($cHdr + ('  [{0}] ' -f $idx) + $cDarkRed + ('{0,-28} ' -f $rTitle) + $stCol + $stLabel + $cRst)
>> "%PS_PLIST%" echo   $idx++
>> "%PS_PLIST%" echo }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_PLIST%"
set "PLIST_RC=%ERRORLEVEL%"
if exist "%PS_PLIST%" del /f /q "%PS_PLIST%" >nul 2>&1

if "%PLIST_RC%"=="2" goto PORT_ACTIONS_MENU

echo.
:PORT_DEL_PROMPT
<nul set /p "=%C_INPUT%Enter rule ID number to DELETE, [A] to delete ALL NovaNET rules, or [B] to cancel: "
set "PDEL_IN="
set /p "PDEL_IN="
<nul set /p "=%C_RESET%"
if defined PDEL_IN set "PDEL_IN=!PDEL_IN:"=!"
if /I "!PDEL_IN!"=="B" goto PORT_ACTIONS_MENU
if "!PDEL_IN!"=="" (
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Input cannot be empty. Enter a rule ID, A, or B.%C_RESET%"
  goto PORT_DEL_PROMPT
)

set "NOVANET_PDEL_IN=!PDEL_IN!"
echo.
call :DOT_ANIM "Saving restore point and deleting NovaNET firewall rule(s)" 2 "no_done"
call :CREATE_SNAPSHOT "Auto: Before Deleting NovaNET Firewall Rule(s)"
if errorlevel 1 (
  call :DOT_ANIM_FAIL
  set "NOVANET_PDEL_IN="
  set "ERR_RETURN_LABEL=MENU"
  goto SHOW_CMD_ERROR
)

set "PS_PDEL=%TEMP%\novanet_pdel_%RANDOM%.ps1"
> "%PS_PDEL%" echo $ErrorActionPreference = 'Stop'
>> "%PS_PDEL%" echo $raw = ($env:NOVANET_PDEL_IN).Trim()
>> "%PS_PDEL%" echo $rules = @(Get-NetFirewallRule -ErrorAction SilentlyContinue ^| Where-Object { $_.DisplayName -like 'NovaNET_Open_*' -or $_.DisplayName -like 'NovaNET_Closed_*' -or $_.Name -like 'NovaNET_Open_*' -or $_.Name -like 'NovaNET_Closed_*' } ^| Sort-Object DisplayName)
>> "%PS_PDEL%" echo if ($rules.Count -eq 0) { exit 2 }
>> "%PS_PDEL%" echo if ($raw -ieq 'A') {
>> "%PS_PDEL%" echo   foreach ($fw in $rules) { Remove-NetFirewallRule -Name $fw.Name -ErrorAction Stop }
>> "%PS_PDEL%" echo } elseif ($raw -match '^\d+$') {
>> "%PS_PDEL%" echo   $idx = [int]$raw
>> "%PS_PDEL%" echo   if ($idx -lt 1 -or $idx -gt $rules.Count) { exit 2 }
>> "%PS_PDEL%" echo   Remove-NetFirewallRule -Name $rules[$idx - 1].Name -ErrorAction Stop
>> "%PS_PDEL%" echo } else {
>> "%PS_PDEL%" echo   exit 2
>> "%PS_PDEL%" echo }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_PDEL%" >nul 2>&1
set "PDEL_RC=%ERRORLEVEL%"
if exist "%PS_PDEL%" del /f /q "%PS_PDEL%" >nul 2>&1
set "NOVANET_PDEL_IN="

if "%PDEL_RC%"=="2" (
  <nul set /p "=%ESC%[2K%ESC%[1G"
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Invalid rule ID. Enter a valid number from the list, A, or B.%C_RESET%"
  goto PORT_DEL_PROMPT
)
if not "%PDEL_RC%"=="0" (
  call :DOT_ANIM_FAIL
  set "ERR_RETURN_LABEL=MENU"
  goto SHOW_CMD_ERROR
)
call :DOT_ANIM_FINISH
echo %C_GREEN%[:D] Deleted NovaNET firewall rule(s) successfully%C_RESET%
echo.
echo %C_PINK%Press any key to refresh firewall config...%C_RESET%
pause >nul
goto PORT_SEARCH

:: ============================================================================
:: [A] RESTORE POINTS & ROLLBACK SYSTEM (ADVANCED)
:: ============================================================================
:RESTORE_POINTS
cls
echo %C_RED_DARK%=== [A] NovaNET BACKUPS ^& SYSTEM RESTORATION ===%C_RESET%
echo %C_PURPLE%Backup Vault: %BACKUP_DIR%%C_RESET%
echo.
echo %C_SUBHDR%--- Saved NovaNET Restore Points (With Timestamps) ---%C_RESET%
echo.
<nul set /p "=%C_PURPLE%"
set "NOVANET_BACKUP_DIR=%BACKUP_DIR%"
set "PS_RP_LIST=%TEMP%\novanet_rplist_%RANDOM%.ps1"
> "%PS_RP_LIST%" echo $dir = $env:NOVANET_BACKUP_DIR
>> "%PS_RP_LIST%" echo $folders = Get-ChildItem -LiteralPath $dir -Directory -Filter 'RP_*' -ErrorAction SilentlyContinue ^| Sort-Object Name -Descending
>> "%PS_RP_LIST%" echo if (-not $folders) { Write-Host 'No NovaNET restore points found yet' } else {
>> "%PS_RP_LIST%" echo   $idx = 1; foreach ($f in $folders) {
>> "%PS_RP_LIST%" echo     $metaFile = Join-Path -Path $f.FullName -ChildPath 'meta.json'; $ts = $null; $lbl = 'Snapshot'
>> "%PS_RP_LIST%" echo     if (Test-Path -LiteralPath $metaFile) { try { $m = Get-Content -LiteralPath $metaFile -Raw ^| ConvertFrom-Json; $ts = $m.Timestamp; if ($m.Label) { $lbl = $m.Label } } catch {} }
>> "%PS_RP_LIST%" echo     if (-not $ts -and $f.Name -match '^RP_(\d{4})(\d{2})(\d{2})_(\d{2})(\d{2})(\d{2})$') { $ts = ($matches[1] + '-' + $matches[2] + '-' + $matches[3] + ' ' + $matches[4] + ':' + $matches[5] + ':' + $matches[6]) }
>> "%PS_RP_LIST%" echo     if (-not $ts) { $ts = $f.CreationTime.ToString('yyyy-MM-dd HH:mm:ss') }
>> "%PS_RP_LIST%" echo     Write-Host ('  [' + $idx + '] ' + $ts + '  ^|  ' + $lbl + '  (' + $f.Name + ')'); $idx++
>> "%PS_RP_LIST%" echo   }
>> "%PS_RP_LIST%" echo }
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_RP_LIST%"
if exist "%PS_RP_LIST%" del /f /q "%PS_RP_LIST%" >nul 2>&1
set "NOVANET_BACKUP_DIR="
<nul set /p "=%C_RESET%"

echo.
echo %C_SUBHDR%--- Restore Point Actions ---%C_RESET%
echo.
echo %C_PURPLE%[C] Create a new NovaNET Restore Point (Firewall + IP/DNS State)%C_RESET%
echo %C_PURPLE%[R] Rollback / Restore from a saved Restore Point%C_RESET%
echo %C_PURPLE%[W] Create a Windows OS System Restore Point (Requires Admin)%C_RESET%
echo %C_PURPLE%[D] Delete a saved Restore Point%C_RESET%
echo %C_PINK%[B] Back to main menu%C_RESET%
echo.

:RP_PROMPT
<nul set /p "=%C_INPUT%Press [C/R/W/D/B]: "
choice /c CRWDB /n >nul
set "RP_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%RP_RC%"=="5" goto MENU
if "%RP_RC%"=="4" goto RP_DELETE
if "%RP_RC%"=="3" goto RP_WIN
if "%RP_RC%"=="2" goto RP_ROLLBACK
if "%RP_RC%"=="1" goto RP_CREATE
goto RP_PROMPT

:RP_CREATE
echo.
echo.
<nul set /p "=%C_INPUT%Enter a label for this restore point (default: Manual Backup): "
set "RP_LBL="
set /p "RP_LBL="
<nul set /p "=%C_RESET%"
if defined RP_LBL set "RP_LBL=!RP_LBL:"=!"
if "!RP_LBL!"=="" set "RP_LBL=Manual Backup"
echo.
call :DOT_ANIM "Capturing firewall rules, IP leases, and DNS config" 2 "no_done"
call :CREATE_SNAPSHOT "!RP_LBL!"
if errorlevel 1 (
  call :DOT_ANIM_FAIL
  set "ERR_RETURN_LABEL=MENU"
  goto SHOW_CMD_ERROR
)
call :DOT_ANIM_FINISH
echo %C_GREEN%[:D] Created restore point successfully%C_RESET%
echo.
echo %C_PINK%Press any key to return to Main Menu...%C_RESET%
pause >nul
goto MENU

:RP_ROLLBACK
echo.
echo.
:RP_RB_PROMPT
<nul set /p "=%C_INPUT%Enter Restore Point ID number or folder name to rollback to (or B to cancel): "
set "RP_ID="
set /p "RP_ID="
<nul set /p "=%C_RESET%"
if defined RP_ID set "RP_ID=!RP_ID:"=!"
if /I "!RP_ID!"=="B" goto RESTORE_POINTS
if "!RP_ID!"=="" (
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Input cannot be empty. Enter a valid ID or folder name (or B to cancel).%C_RESET%"
  goto RP_RB_PROMPT
)
set "NOVANET_RP_ID=!RP_ID!"
set "NOVANET_BACKUP_DIR=%BACKUP_DIR%"
echo.
call :DOT_ANIM "Rolling back firewall and network settings" 2 "no_done"
set "PS_RP_RB=%TEMP%\novanet_rprb_%RANDOM%.ps1"
> "%PS_RP_RB%" echo $ErrorActionPreference = 'Stop'
>> "%PS_RP_RB%" echo $dir = $env:NOVANET_BACKUP_DIR; $raw = ($env:NOVANET_RP_ID).Trim(); $folders = @(Get-ChildItem -LiteralPath $dir -Directory -Filter 'RP_*' -ErrorAction SilentlyContinue ^| Sort-Object Name -Descending)
>> "%PS_RP_RB%" echo $targetObj = $null
>> "%PS_RP_RB%" echo if ($raw -match '^\d+$') { $idx = [int]$raw; if ($idx -ge 1 -and $idx -le $folders.Count) { $targetObj = $folders[$idx - 1] } }
>> "%PS_RP_RB%" echo if (-not $targetObj) { $targetObj = $folders ^| Where-Object { $_.Name -ieq $raw } ^| Select-Object -First 1 }
>> "%PS_RP_RB%" echo if (-not $targetObj) { exit 2 }
>> "%PS_RP_RB%" echo $target = $targetObj.FullName
>> "%PS_RP_RB%" echo $fwFile = Join-Path -Path $target -ChildPath 'firewall.wfw'; if (Test-Path -LiteralPath $fwFile) { netsh advfirewall import "$fwFile" ^| Out-Null; if ($LASTEXITCODE -ne 0) { exit 1 } }
>> "%PS_RP_RB%" echo $netFile = Join-Path -Path $target -ChildPath 'network_state.json'; if (Test-Path -LiteralPath $netFile) {
>> "%PS_RP_RB%" echo   $states = Get-Content -LiteralPath $netFile -Raw ^| ConvertFrom-Json; foreach ($s in $states) {
>> "%PS_RP_RB%" echo     $adapter = Get-NetAdapter -Name $s.Name -ErrorAction SilentlyContinue; if (-not $adapter) { continue }
>> "%PS_RP_RB%" echo     if ($s.Dhcp -eq 'Enabled') {
>> "%PS_RP_RB%" echo       $curIf = Get-NetIPInterface -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue
>> "%PS_RP_RB%" echo       if (-not $curIf -or $curIf.Dhcp -ne 'Enabled') { Set-NetIPInterface -InterfaceIndex $adapter.ifIndex -Dhcp Enabled -ErrorAction Stop }
>> "%PS_RP_RB%" echo       Set-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -ResetServerAddresses -ErrorAction Stop
>> "%PS_RP_RB%" echo     } elseif ($s.IPs -and $s.IPs.Count -gt 0) {
>> "%PS_RP_RB%" echo       Remove-NetIPAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 -Confirm:$false -ErrorAction SilentlyContinue; Remove-NetRoute -InterfaceIndex $adapter.ifIndex -DestinationPrefix '0.0.0.0/0' -Confirm:$false -ErrorAction SilentlyContinue; $firstIp = $s.IPs[0]
>> "%PS_RP_RB%" echo       if ($s.Gateway) { New-NetIPAddress -InterfaceIndex $adapter.ifIndex -IPAddress $firstIp.IPAddress -PrefixLength $firstIp.PrefixLength -DefaultGateway $s.Gateway -ErrorAction Stop ^| Out-Null } else { New-NetIPAddress -InterfaceIndex $adapter.ifIndex -IPAddress $firstIp.IPAddress -PrefixLength $firstIp.PrefixLength -ErrorAction Stop ^| Out-Null }
>> "%PS_RP_RB%" echo       if ($s.DnsServers -and $s.DnsServers.Count -gt 0) { Set-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -ServerAddresses $s.DnsServers -ErrorAction Stop }
>> "%PS_RP_RB%" echo     }
>> "%PS_RP_RB%" echo   }
>> "%PS_RP_RB%" echo }
>> "%PS_RP_RB%" echo ipconfig /flushdns ^| Out-Null
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_RP_RB%" >nul 2>&1
set "RB_RC=%ERRORLEVEL%"
if exist "%PS_RP_RB%" del /f /q "%PS_RP_RB%" >nul 2>&1
set "NOVANET_RP_ID="
set "NOVANET_BACKUP_DIR="

if "%RB_RC%"=="2" (
  <nul set /p "=%ESC%[2K%ESC%[1G"
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Restore point not found. Enter a valid ID or folder name (or B to cancel).%C_RESET%"
  goto RP_RB_PROMPT
)
if not "%RB_RC%"=="0" (
  call :DOT_ANIM_FAIL
  set "ERR_RETURN_LABEL=MENU"
  goto SHOW_CMD_ERROR
)
call :DOT_ANIM_FINISH
echo %C_GREEN%[:D] Rolled back configuration successfully%C_RESET%
echo.
echo %C_PINK%Press any key to return to Main Menu...%C_RESET%
pause >nul
goto MENU

:RP_WIN
echo.
echo.
<nul set /p "=%C_INPUT%Enter Windows System Restore description (default: NovaNET Checkpoint): "
set "WIN_RP_DESC="
set /p "WIN_RP_DESC="
<nul set /p "=%C_RESET%"
if defined WIN_RP_DESC set "WIN_RP_DESC=!WIN_RP_DESC:"=!"
if "!WIN_RP_DESC!"=="" set "WIN_RP_DESC=NovaNET Checkpoint"
set "NOVANET_WIN_RP_DESC=!WIN_RP_DESC!"
echo.
call :DOT_ANIM "Requesting Windows OS System Restore Point" 2 "no_done"
set "PS_WIN_RP=%TEMP%\novanet_winrp_%RANDOM%.ps1"
> "%PS_WIN_RP%" echo $ErrorActionPreference = 'Stop'
>> "%PS_WIN_RP%" echo $desc = $env:NOVANET_WIN_RP_DESC
>> "%PS_WIN_RP%" echo $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
>> "%PS_WIN_RP%" echo if (-not $isAdmin) { exit 1 }
>> "%PS_WIN_RP%" echo Enable-ComputerRestore -Drive ($env:SystemDrive + '\') -ErrorAction SilentlyContinue
>> "%PS_WIN_RP%" echo Checkpoint-Computer -Description $desc -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_WIN_RP%" >nul 2>&1
set "WIN_RC=%ERRORLEVEL%"
if exist "%PS_WIN_RP%" del /f /q "%PS_WIN_RP%" >nul 2>&1
set "NOVANET_WIN_RP_DESC="

if not "%WIN_RC%"=="0" (
  call :DOT_ANIM_FAIL
  set "ERR_RETURN_LABEL=MENU"
  goto SHOW_CMD_ERROR
)
call :DOT_ANIM_FINISH
echo %C_GREEN%[:D] Created Windows System Restore Point successfully%C_RESET%
echo.
echo %C_PINK%Press any key to return to Main Menu...%C_RESET%
pause >nul
goto MENU

:RP_DELETE
echo.
echo.
:RP_DEL_PROMPT
<nul set /p "=%C_INPUT%Enter Restore Point ID number or folder name to DELETE (or B to cancel): "
set "DEL_ID="
set /p "DEL_ID="
<nul set /p "=%C_RESET%"
if defined DEL_ID set "DEL_ID=!DEL_ID:"=!"
if /I "!DEL_ID!"=="B" goto RESTORE_POINTS
if "!DEL_ID!"=="" (
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Input cannot be empty. Enter a valid ID or folder name (or B to cancel).%C_RESET%"
  goto RP_DEL_PROMPT
)
set "NOVANET_DEL_ID=!DEL_ID!"
set "NOVANET_BACKUP_DIR=%BACKUP_DIR%"
echo.
call :DOT_ANIM "Deleting restore point" 1 "no_done"
set "PS_DEL=%TEMP%\novanet_del_%RANDOM%.ps1"
> "%PS_DEL%" echo $ErrorActionPreference = 'Stop'
>> "%PS_DEL%" echo $dir = $env:NOVANET_BACKUP_DIR; $raw = ($env:NOVANET_DEL_ID).Trim(); $folders = @(Get-ChildItem -LiteralPath $dir -Directory -Filter 'RP_*' -ErrorAction SilentlyContinue ^| Sort-Object Name -Descending)
>> "%PS_DEL%" echo $target = $null
>> "%PS_DEL%" echo if ($raw -match '^\d+$') { $idx = [int]$raw; if ($idx -ge 1 -and $idx -le $folders.Count) { $target = $folders[$idx - 1] } }
>> "%PS_DEL%" echo if (-not $target) { $target = $folders ^| Where-Object { $_.Name -ieq $raw } ^| Select-Object -First 1 }
>> "%PS_DEL%" echo if (-not $target) { exit 2 }
>> "%PS_DEL%" echo Remove-Item -LiteralPath $target.FullName -Recurse -Force
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_DEL%" >nul 2>&1
set "DEL_RC=%ERRORLEVEL%"
if exist "%PS_DEL%" del /f /q "%PS_DEL%" >nul 2>&1
set "NOVANET_DEL_ID="
set "NOVANET_BACKUP_DIR="

if "%DEL_RC%"=="2" (
  <nul set /p "=%ESC%[2K%ESC%[1G"
  cmd /v:off /c "echo %C_RED_BRIGHT%[!] Restore point not found. Enter a valid ID or folder name (or B to cancel).%C_RESET%"
  goto RP_DEL_PROMPT
)
if not "%DEL_RC%"=="0" (
  call :DOT_ANIM_FAIL
  set "ERR_RETURN_LABEL=MENU"
  goto SHOW_CMD_ERROR
)
call :DOT_ANIM_FINISH
echo %C_GREEN%[:D] Deleted restore point successfully%C_RESET%
echo.
echo %C_PINK%Press any key to return to Main Menu...%C_RESET%
pause >nul
goto MENU

:EXIT_APP
if exist "%SLEEP_VBS%" del /f /q "%SLEEP_VBS%" >nul 2>&1
cls
echo %C_PINK%Exiting NovaNET...%C_RESET%
endlocal
exit /b 0