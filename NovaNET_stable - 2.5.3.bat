:: Welcome to NovaNET, a little project ive been working on
:: This tool was coded by SuperNova - with the help of Gemini Hydrogen for colouring and debugging
:: Feel free to edit and explore all the code, and make changes - always include credits to SuperNova ofc

@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title NovaNET V2.5.3

:: Run as Admin (auto)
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

:: Capture ESC character (0x1B) and ensure fast shared sleep helper exists
for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"
set "SLEEP_VBS=%TEMP%\novanet_sleep.vbs"
if not exist "%SLEEP_VBS%" > "%SLEEP_VBS%" echo If WScript.Arguments.Count ^> 0 Then WScript.Sleep CLng(WScript.Arguments(0))

:: Backup Directory & Persistent Favorites Store
set "BACKUP_DIR=%USERPROFILE%\NovaNET_Backups"
if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%" >nul 2>&1
set "FAV_FILE=%BACKUP_DIR%\favorites.txt"

:: Advanced Mode State (0 = Hidden, 1 = Unlocked)
set "ADV_UNLOCKED=0"

:: Colours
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
echo %C_PINK% ███╗   ██╗   ██████╗   ██╗   ██╗   █████╗   ███╗   ██╗  ███████╗  ████████╗%C_RESET%
echo %C_PINK% ████╗  ██║  ██╔═══██╗  ██║   ██║  ██╔══██╗  ████╗  ██║  ██╔════╝  ╚══██╔══╝%C_RESET%
echo %C_PINK% ██╔██╗ ██║  ██║   ██║  ██║   ██║  ███████║  ██╔██╗ ██║  █████╗       ██║   %C_RESET%
echo %C_PINK% ██║╚██╗██║  ██║   ██║  ╚██╗ ██╔╝  ██╔══██║  ██║╚██╗██║  ██╔══╝       ██║   %C_RESET%
echo %C_PINK% ██║ ╚████║  ╚██████╔╝   ╚████╔╝   ██║  ██║  ██║ ╚████║  ███████╗     ██║   %C_RESET%
echo %C_PINK% ╚═╝  ╚═══╝   ╚═════╝     ╚═══╝    ╚═╝  ╚═╝  ╚═╝  ╚═══╝  ╚══════╝     ╚═╝   %C_RESET%
echo %C_PINK% --------------- Network Configuration / Diagnostic Toolbox ----------------%C_RESET%
echo.
:: DO NOT REMOVE THE LINE BELOW, YOU MAY ADD YOUR OWN NAME FOR MODDED VERSIONS BUT REMOVING SUPERNOVA'S NAME IS NOT ALLOWED D:<
echo %C_PURPLE% - - - - - - - - - - - - - Developed by %C_RED_DARK%SuperNova%C_PURPLE% - - - - - - - - - - - - -%C_RESET%
echo.
echo %C_SUBHDR%----- Standard Options ----- %C_RESET%
echo.
echo %C_SUBHDR%[1] %C_PURPLE%Show IP/MAC Info%C_RESET%
echo %C_SUBHDR%[2] %C_PURPLE%Show Computer Specifications%C_RESET%
echo %C_SUBHDR%[3] %C_PURPLE%Network Devices Sweeper%C_RESET%
echo %C_SUBHDR%[4] %C_PURPLE%Network Troubleshooter ^& Diagnostic%C_RESET%
echo %C_SUBHDR%[5] %C_PURPLE%Network Bandwidth Test%C_RESET%
echo %C_SUBHDR%[6] %C_PURPLE%Live Network Latency Monitor%C_RESET%
echo.
echo %C_SUBHDR%----- Local AI Tools (V's HALO / LLM / Diffusion) -----%C_RESET%
echo.
echo %C_SUBHDR%[7] %C_PURPLE%API Latency, TTFT ^& Tok/s Probe%C_RESET%
echo %C_SUBHDR%[8] %C_PURPLE%LAN Link Speed ^& NovaNET Throughput Checker%C_RESET%
echo %C_SUBHDR%[9] %C_PURPLE%AMD GPU VRAM Process Viewer ^& Monitor%C_RESET%
echo %C_SUBHDR%[A] %C_PURPLE%NovaNET x HALO - AI Agent Watchdog%C_RESET%
if "%ADV_UNLOCKED%"=="1" (
  echo.
  echo %C_SUBHDR%--- Advanced Options ^(%C_RED_BRIGHT%USE AT YOUR OWN RISK%C_SUBHDR%^) ---%C_RESET%
  echo.
  echo %C_SUBHDR%[B] %C_PURPLE%NovaNET x Windows - Firewall Configuration%C_RESET%
  echo %C_SUBHDR%[C] %C_PURPLE%NovaNET x Windows - Restoration ^& Rollback Sector%C_RESET%
  echo %C_SUBHDR%[D] %C_PURPLE%NovaNET Packet Sniffer ^& IPv4 Header Inspector%C_RESET%
)
echo.
echo %C_SUBHDR%[0] %C_PURPLE%Exit%C_RESET%
echo.
if "%ADV_UNLOCKED%"=="0" (
  <nul set /p "=%C_INPUT%Press a key to select: %ESC%[2B%ESC%[1G%C_DARK_GREY%[i] TIP: Press 'H' to enable advanced mode%C_RESET%%ESC%[2A%ESC%[23G%C_INPUT%"
  choice /c 0123456789AH /n >nul
  set "MENU_RC=!ERRORLEVEL!"
  <nul set /p "=%C_RESET%%ESC%[2B%ESC%[2K%ESC%[2A"
  if "!MENU_RC!"=="12" goto ADV_PROMPT
  if "!MENU_RC!"=="11" goto AI_WATCHDOG
  if "!MENU_RC!"=="10" goto VRAM_MONITOR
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
  choice /c 0123456789ABCDH /n >nul
  set "MENU_RC=!ERRORLEVEL!"
  <nul set /p "=%C_RESET%"
  if "!MENU_RC!"=="15" goto ADV_PROMPT
  if "!MENU_RC!"=="14" goto PACKET_SNIFFER
  if "!MENU_RC!"=="13" goto RESTORE_POINTS
  if "!MENU_RC!"=="12" goto PORT_SEARCH
  if "!MENU_RC!"=="11" goto AI_WATCHDOG
  if "!MENU_RC!"=="10" goto VRAM_MONITOR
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
:: STANDARDIZED ERROR & PORT VALIDATION HELPERS
:: ============================================================================
:PRINT_ERR
setlocal DisableDelayedExpansion
echo %C_RED_BRIGHT%[!] %~1%C_RESET%
endlocal
exit /b 0

:VALIDATE_PORT
set "VP_RAW=%~1"
if "!VP_RAW!"=="" exit /b 1
if "!VP_RAW!" neq "!VP_RAW: =!" exit /b 1
if not "!VP_RAW:~5,1!"=="" exit /b 1
for /f "delims=0123456789" %%N in ("!VP_RAW!") do exit /b 1
for /f "tokens=* delims=0" %%Z in ("!VP_RAW!") do set "VP_RAW=%%Z"
if "!VP_RAW!"=="" exit /b 1
if !VP_RAW! LSS 1 exit /b 1
if !VP_RAW! GTR 65535 exit /b 1
if not "%~2"=="" set "%~2=!VP_RAW!"
exit /b 0

:SHOW_CMD_ERROR
echo.
call :PRINT_ERR "NovaNET failed to execute the command: Unexpected Error"
echo.
echo %C_PINK%Press any key to return to Main Menu...%C_RESET%
pause >nul
if "!ERR_RETURN_LABEL!"=="" goto MENU
goto !ERR_RETURN_LABEL!

:: ============================================================================
:: PERSISTENT FAVORITES & TARGET IP/HOST SELECTOR SUBROUTINES
:: ============================================================================
:: Format in %FAV_FILE%: TARGET|LABEL|MAC|PIN  (empty LABEL/MAC stored as -)
:FAV_UPSERT
set "FU_TGT=%~1"
set "FU_LBL=%~2"
set "FU_MAC=%~3"
set "FU_PIN=%~4"
if "!FU_TGT!"=="" exit /b 1
set "FU_TGT=!FU_TGT:|=!"
if "!FU_LBL!"=="" set "FU_LBL=Recent"
set "FU_LBL=!FU_LBL:|=!"
if "!FU_MAC!"=="" set "FU_MAC=-"
set "FU_MAC=!FU_MAC:|=!"
if "!FU_PIN!"=="" set "FU_PIN=0"
if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%" >nul 2>&1

set "FU_FOUND=0"
if exist "%FAV_FILE%" (
  for /f "usebackq tokens=1-4 delims=|" %%A in ("%FAV_FILE%") do (
    if /I "%%~A"=="!FU_TGT!" set "FU_FOUND=1"
  )
)
:: If auto-saving a recent (PIN=0) and target is already saved, keep existing entry intact
if "!FU_PIN!"=="0" if "!FU_FOUND!"=="1" exit /b 0

set "FAV_TMP=%FAV_FILE%.tmp"
if exist "!FAV_TMP!" del /f /q "!FAV_TMP!" >nul 2>&1
set /a "FU_REC_CNT=0"

:: Write updated/new pinned entry first if PIN=1
if "!FU_PIN!"=="1" (
  >> "!FAV_TMP!" echo !FU_TGT!^|!FU_LBL!^|!FU_MAC!^|1
)
if exist "%FAV_FILE%" (
  for /f "usebackq tokens=1-4 delims=|" %%A in ("%FAV_FILE%") do (
    if /I not "%%~A"=="!FU_TGT!" (
      if "%%~D"=="1" (
        >> "!FAV_TMP!" echo %%~A^|%%~B^|%%~C^|1
      ) else (
        if !FU_REC_CNT! LSS 7 (
          set /a "FU_REC_CNT+=1"
          >> "!FAV_TMP!" echo %%~A^|%%~B^|%%~C^|0
        )
      )
    )
  )
)
if "!FU_PIN!"=="0" (
  >> "!FAV_TMP!" echo !FU_TGT!^|!FU_LBL!^|!FU_MAC!^|0
)
if exist "!FAV_TMP!" move /y "!FAV_TMP!" "%FAV_FILE%" >nul 2>&1
exit /b 0

:PROMPT_TARGET
set "PT_TITLE=%~1"
set "PT_DEF=%~2"
set "PT_OUT=%~3"

:PT_LOOP
set /a "FAV_COUNT=0"
for /f "tokens=1 delims==" %%V in ('set FAV_IP_ 2^>nul') do set "%%V="
for /f "tokens=1 delims==" %%V in ('set FAV_LB_ 2^>nul') do set "%%V="
for /f "tokens=1 delims==" %%V in ('set FAV_MC_ 2^>nul') do set "%%V="
for /f "tokens=1 delims==" %%V in ('set FAV_PN_ 2^>nul') do set "%%V="

if exist "%FAV_FILE%" (
  :: Pass 1: Pinned favorites first
  for /f "usebackq tokens=1-4 delims=|" %%A in ("%FAV_FILE%") do (
    if "%%~D"=="1" if !FAV_COUNT! LSS 15 (
      set /a "FAV_COUNT+=1"
      set "FAV_IP_!FAV_COUNT!=%%~A"
      set "FAV_LB_!FAV_COUNT!=%%~B"
      set "FAV_MC_!FAV_COUNT!=%%~C"
      set "FAV_PN_!FAV_COUNT!=1"
    )
  )
  :: Pass 2: Unpinned recent targets
  for /f "usebackq tokens=1-4 delims=|" %%A in ("%FAV_FILE%") do (
    if not "%%~D"=="1" if !FAV_COUNT! LSS 15 (
      set /a "FAV_COUNT+=1"
      set "FAV_IP_!FAV_COUNT!=%%~A"
      set "FAV_LB_!FAV_COUNT!=%%~B"
      set "FAV_MC_!FAV_COUNT!=%%~C"
      set "FAV_PN_!FAV_COUNT!=0"
    )
  )
)

if !FAV_COUNT! GTR 0 (
  echo %C_SUBHDR%--- Saved Favorites ^& Recent Targets ---%C_RESET%
  echo.
  for /L %%I in (1,1,!FAV_COUNT!) do (
    set "D_IP=!FAV_IP_%%I!                    "
    set "D_IP=!D_IP:~0,20!"
    set "D_LB=!FAV_LB_%%I!"
    if "!D_LB!"=="-" set "D_LB=Recent"
    if "!FAV_PN_%%I!"=="1" (
      echo   %C_SUBHDR%[%%I] %C_CYAN%!D_IP! %C_PURPLE%!D_LB! %C_YELLOW%[PIN]%C_RESET%
    ) else (
      echo   %C_SUBHDR%[%%I] %C_PURPLE%!D_IP! %C_DARK_GREY%^(!D_LB!^)%C_RESET%
    )
  )
  echo.
) else (
  echo %C_DARK_GREY%[i] No saved targets yet - entered IPs/hosts are auto-remembered in Favorites.%C_RESET%
  echo.
)

if "!PT_DEF!"=="" (
  if !FAV_COUNT! GTR 0 (
    <nul set /p "=%C_INPUT%!PT_TITLE! (1-!FAV_COUNT!, custom IP/host, [M] Manage, or B to cancel): "
  ) else (
    <nul set /p "=%C_INPUT%!PT_TITLE! (type IP/host, [M] Manage, or B to cancel): "
  )
) else (
  if !FAV_COUNT! GTR 0 (
    <nul set /p "=%C_INPUT%!PT_TITLE! (1-!FAV_COUNT!, custom IP/host, [M] Manage, Enter=!PT_DEF!, B=Cancel): "
  ) else (
    <nul set /p "=%C_INPUT%!PT_TITLE! (default !PT_DEF!, [M] Manage, or B to cancel): "
  )
)
set "PT_IN="
set /p "PT_IN="
<nul set /p "=%C_RESET%"
if defined PT_IN set "PT_IN=!PT_IN:"=!"
if /I "!PT_IN!"=="B" exit /b 1
if /I "!PT_IN!"=="M" (
  call :FAV_MANAGER
  echo.
  goto PT_LOOP
)
if "!PT_IN!"=="" (
  if "!PT_DEF!"=="" (
    call :PRINT_ERR "Target cannot be empty. Pick a # from Favorites, enter an IP/hostname, or B to cancel."
    goto PT_LOOP
  )
  set "!PT_OUT!=!PT_DEF!"
  exit /b 0
)

:: Check if user selected a numeric Favorite ID (1..FAV_COUNT)
set "PT_IS_NUM=1"
if !FAV_COUNT! EQU 0 set "PT_IS_NUM=0"
if "!PT_IS_NUM!"=="1" (
  if "!PT_IN!" neq "!PT_IN: =!" set "PT_IS_NUM=0"
  if not "!PT_IN:~2,1!"=="" set "PT_IS_NUM=0"
  for /f "delims=0123456789" %%N in ("!PT_IN!") do set "PT_IS_NUM=0"
)
if "!PT_IS_NUM!"=="1" (
  for /f "tokens=* delims=0" %%Z in ("!PT_IN!") do set "PT_IDX=%%Z"
  if not "!PT_IDX!"=="" (
    if !PT_IDX! GEQ 1 if !PT_IDX! LEQ !FAV_COUNT! (
      for %%K in (!PT_IDX!) do (
        set "!PT_OUT!=!FAV_IP_%%K!"
        echo %C_GREEN%[i] Selected Favorite: %C_CYAN%!FAV_IP_%%K! %C_PURPLE%^(!FAV_LB_%%K!^)%C_RESET%
      )
      exit /b 0
    )
  )
)

:: Otherwise validate custom IP or hostname and auto-remember in Favorites
if "!PT_IN!" neq "!PT_IN: =!" (
  call :PRINT_ERR "Target cannot contain spaces. Enter a valid IP, hostname, or Favorite #."
  goto PT_LOOP
)
if "!PT_IN!" neq "!PT_IN:|=!" (
  call :PRINT_ERR "Target cannot contain the pipe character."
  goto PT_LOOP
)
call :FAV_UPSERT "!PT_IN!" "Recent" "-" "0"
set "!PT_OUT!=!PT_IN!"
exit /b 0

:FAV_MANAGER
echo.
echo %C_HEADER%=== NovaNET FAVORITES MANAGER ===%C_RESET%
echo %C_DARK_GREY%Vault: %FAV_FILE%%C_RESET%
echo.
set /a "FM_CNT=0"
if exist "%FAV_FILE%" (
  for /f "usebackq tokens=1-4 delims=|" %%A in ("%FAV_FILE%") do (
    set /a "FM_CNT+=1"
    set "FM_IP_!FM_CNT!=%%~A"
    set "FM_LB_!FM_CNT!=%%~B"
    set "FM_MC_!FM_CNT!=%%~C"
    set "FM_PN_!FM_CNT!=%%~D"
    set "FM_TAG=Recent"
    set "FM_COL=%C_DARK_GREY%"
    if "%%~D"=="1" (
      set "FM_TAG=PINNED"
      set "FM_COL=%C_YELLOW%"
    )
    set "FM_DIP=%%~A                    "
    set "FM_DIP=!FM_DIP:~0,18!"
    set "FM_DLB=%%~B                    "
    set "FM_DLB=!FM_DLB:~0,18!"
    echo   %C_SUBHDR%[!FM_CNT!] %C_CYAN%!FM_DIP! %C_PURPLE%!FM_DLB! %C_DARK_GREY%MAC:%%~C  !FM_COL![!FM_TAG!]%C_RESET%
  )
)
if !FM_CNT! EQU 0 echo %C_PURPLE%  No saved favorites or recents yet.%C_RESET%
echo.
echo %C_SUBHDR%[A] %C_PURPLE%Add ^& Pin New Target   %C_SUBHDR%[P] %C_PURPLE%Edit/Rename #   %C_SUBHDR%[D] %C_PURPLE%Delete #   %C_SUBHDR%[C] %C_PURPLE%Clear Recents   %C_PINK%[B] Back%C_RESET%
echo.
<nul set /p "=%C_INPUT%Press [A/P/D/C/B]: "
choice /c APDCB /n >nul
set "FM_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%FM_RC%"=="5" exit /b 0
if "%FM_RC%"=="1" goto FM_ADD
if "%FM_RC%"=="2" goto FM_PIN
if "%FM_RC%"=="3" goto FM_DEL
if "%FM_RC%"=="4" goto FM_CLEAR
goto FAV_MANAGER

:FM_ADD
echo.
<nul set /p "=%C_INPUT%Enter IP or hostname to pin (or B to cancel): "
set "FA_IP="
set /p "FA_IP="
<nul set /p "=%C_RESET%"
if defined FA_IP set "FA_IP=!FA_IP:"=!"
if /I "!FA_IP!"=="B" goto FAV_MANAGER
if "!FA_IP!"=="" goto FAV_MANAGER
if "!FA_IP!" neq "!FA_IP: =!" (
  call :PRINT_ERR "Target cannot contain spaces."
  goto FM_ADD
)
<nul set /p "=%C_INPUT%Enter friendly label (e.g. AX-03 Laptop, HALO Rig): "
set "FA_LB="
set /p "FA_LB="
<nul set /p "=%C_RESET%"
if defined FA_LB set "FA_LB=!FA_LB:"=!"
if "!FA_LB!"=="" set "FA_LB=Pinned Host"
<nul set /p "=%C_INPUT%Optional MAC for Wake-on-LAN (AA-BB-CC-DD-EE-FF, or Enter to skip): "
set "FA_MC="
set /p "FA_MC="
<nul set /p "=%C_RESET%"
if defined FA_MC set "FA_MC=!FA_MC:"=!"
if "!FA_MC!"=="" set "FA_MC=-"
call :FAV_UPSERT "!FA_IP!" "!FA_LB!" "!FA_MC!" "1"
echo %C_GREEN%[:D] Pinned !FA_IP! (!FA_LB!) to Favorites.%C_RESET%
goto FAV_MANAGER

:FM_PIN
echo.
if !FM_CNT! EQU 0 goto FAV_MANAGER
<nul set /p "=%C_INPUT%Enter # to edit/rename (1-!FM_CNT!, or B to cancel): "
set "FP_ID="
set /p "FP_ID="
<nul set /p "=%C_RESET%"
if defined FP_ID set "FP_ID=!FP_ID:"=!"
if /I "!FP_ID!"=="B" goto FAV_MANAGER
set "FP_OK=1"
if "!FP_ID!"=="" set "FP_OK=0"
if "!FP_ID!" neq "!FP_ID: =!" set "FP_OK=0"
if "!FP_OK!"=="1" for /f "delims=0123456789" %%N in ("!FP_ID!") do set "FP_OK=0"
if "!FP_OK!"=="1" (
  if !FP_ID! LSS 1 set "FP_OK=0"
  if !FP_ID! GTR !FM_CNT! set "FP_OK=0"
)
if "!FP_OK!"=="0" (
  call :PRINT_ERR "Invalid entry number."
  goto FAV_MANAGER
)
for %%K in (!FP_ID!) do (
  set "FP_OLD_TGT=!FM_IP_%%K!"
  set "FP_OLD_LBL=!FM_LB_%%K!"
  set "FP_MAC=!FM_MC_%%K!"
)
<nul set /p "=%C_INPUT%New friendly name/hostname for !FP_OLD_TGT! (Enter to keep '!FP_OLD_LBL!', B=Cancel): "
set "FP_LBL="
set /p "FP_LBL="
<nul set /p "=%C_RESET%"
if defined FP_LBL set "FP_LBL=!FP_LBL:"=!"
if /I "!FP_LBL!"=="B" goto FAV_MANAGER
if "!FP_LBL!"=="" set "FP_LBL=!FP_OLD_LBL!"
<nul set /p "=%C_INPUT%New IP/target (Enter to keep '!FP_OLD_TGT!', B=Cancel): "
set "FP_NEW_TGT="
set /p "FP_NEW_TGT="
<nul set /p "=%C_RESET%"
if defined FP_NEW_TGT set "FP_NEW_TGT=!FP_NEW_TGT:"=!"
if /I "!FP_NEW_TGT!"=="B" goto FAV_MANAGER
if "!FP_NEW_TGT!"=="" set "FP_NEW_TGT=!FP_OLD_TGT!"
if "!FP_NEW_TGT!" neq "!FP_NEW_TGT: =!" (
  call :PRINT_ERR "Target IP/host cannot contain spaces."
  goto FAV_MANAGER
)
if /I not "!FP_NEW_TGT!"=="!FP_OLD_TGT!" (
  set "FAV_TMP=%FAV_FILE%.tmp"
  if exist "!FAV_TMP!" del /f /q "!FAV_TMP!" >nul 2>&1
  if exist "%FAV_FILE%" (
    for /f "usebackq tokens=1-4 delims=|" %%A in ("%FAV_FILE%") do (
      if /I not "%%~A"=="!FP_OLD_TGT!" >> "!FAV_TMP!" echo %%~A^|%%~B^|%%~C^|%%~D
    )
  )
  if exist "!FAV_TMP!" move /y "!FAV_TMP!" "%FAV_FILE%" >nul 2>&1
)
call :FAV_UPSERT "!FP_NEW_TGT!" "!FP_LBL!" "!FP_MAC!" "1"
echo %C_GREEN%[:D] Updated Favorite: !FP_NEW_TGT! ^(!FP_LBL!^).%C_RESET%
goto FAV_MANAGER

:FM_DEL
echo.
if !FM_CNT! EQU 0 goto FAV_MANAGER
<nul set /p "=%C_INPUT%Enter # to delete (1-!FM_CNT!, or B to cancel): "
set "FD_ID="
set /p "FD_ID="
<nul set /p "=%C_RESET%"
if defined FD_ID set "FD_ID=!FD_ID:"=!"
if /I "!FD_ID!"=="B" goto FAV_MANAGER
set "FD_OK=1"
if "!FD_ID!"=="" set "FD_OK=0"
if "!FD_ID!" neq "!FD_ID: =!" set "FD_OK=0"
if "!FD_OK!"=="1" for /f "delims=0123456789" %%N in ("!FD_ID!") do set "FD_OK=0"
if "!FD_OK!"=="1" (
  if !FD_ID! LSS 1 set "FD_OK=0"
  if !FD_ID! GTR !FM_CNT! set "FD_OK=0"
)
if "!FD_OK!"=="0" (
  call :PRINT_ERR "Invalid entry number."
  goto FAV_MANAGER
)
for %%K in (!FD_ID!) do set "FD_TGT=!FM_IP_%%K!"
set "FAV_TMP=%FAV_FILE%.tmp"
if exist "!FAV_TMP!" del /f /q "!FAV_TMP!" >nul 2>&1
if exist "%FAV_FILE%" (
  for /f "usebackq tokens=1-4 delims=|" %%A in ("%FAV_FILE%") do (
    if /I not "%%~A"=="!FD_TGT!" >> "!FAV_TMP!" echo %%~A^|%%~B^|%%~C^|%%~D
  )
)
if exist "!FAV_TMP!" (move /y "!FAV_TMP!" "%FAV_FILE%" >nul 2>&1) else (del /f /q "%FAV_FILE%" >nul 2>&1)
echo %C_GREEN%[:D] Removed !FD_TGT! from Favorites.%C_RESET%
goto FAV_MANAGER

:FM_CLEAR
echo.
if exist "%FAV_FILE%" (
  set "FAV_TMP=%FAV_FILE%.tmp"
  if exist "!FAV_TMP!" del /f /q "!FAV_TMP!" >nul 2>&1
  for /f "usebackq tokens=1-4 delims=|" %%A in ("%FAV_FILE%") do (
    if "%%~D"=="1" >> "!FAV_TMP!" echo %%~A^|%%~B^|%%~C^|1
  )
  if exist "!FAV_TMP!" (move /y "!FAV_TMP!" "%FAV_FILE%" >nul 2>&1) else (del /f /q "%FAV_FILE%" >nul 2>&1)
)
echo %C_GREEN%[:D] Cleared unpinned recent targets (pinned favorites preserved).%C_RESET%
goto FAV_MANAGER

:: ============================================================================
:: HIDDEN ADVANCED MODE VBS WARNING PROMPT
:: ============================================================================
:ADV_PROMPT
set "VBS_FILE=%TEMP%\novanet_adv_%RANDOM%.vbs"
set "VBS_RES=%TEMP%\novanet_adv_res_%RANDOM%.txt"
if exist "%VBS_FILE%" del /f /q "%VBS_FILE%" >nul 2>&1
if exist "%VBS_RES%" del /f /q "%VBS_RES%" >nul 2>&1

> "%VBS_FILE%" echo Set fso = CreateObject("Scripting.FileSystemObject")
>> "%VBS_FILE%" echo msg = "Advanced mode should only be used for intricate diagnostics and by people who are experienced in computer systems. These tools may cause damage to your device if used incorrectly." ^& vbCrLf ^& vbCrLf ^& "SuperNova does not take any responsibility for any damage caused to your device, as it is your full responsibility to use these tools correctly and safely." ^& vbCrLf ^& vbCrLf ^& "It is recommended to create a recovery point using option C after enabling." ^& vbCrLf ^& vbCrLf ^& "Do you want to continue?"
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
:: REUSABLE PERCENTAGE PROGRESS SUBROUTINES (PROGRESS BAR)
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
  cscript //NoLogo "%SLEEP_VBS%" 40 >nul 2>&1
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

setlocal DisableDelayedExpansion
> "%PS_SNAP%" echo $ErrorActionPreference = 'Stop'
>> "%PS_SNAP%" echo $dir = "$env:NOVANET_BACKUP_DIR"
>> "%PS_SNAP%" echo $lbl = "$env:NOVANET_SNAP_LABEL"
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
>> "%PS_SNAP%" echo $allIf = @(Get-NetIPInterface -AddressFamily IPv4 -ErrorAction SilentlyContinue)
>> "%PS_SNAP%" echo $allIps = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue ^| Where-Object { $_.IPAddress -notlike '169.254.*' })
>> "%PS_SNAP%" echo $allGws = @(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Sort-Object RouteMetric)
>> "%PS_SNAP%" echo $allDns = @(Get-DnsClientServerAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue)
>> "%PS_SNAP%" echo $state = foreach ($a in $adapters) {
>> "%PS_SNAP%" echo   $ifIdx = $a.ifIndex
>> "%PS_SNAP%" echo   $ipInterface = $allIf ^| Where-Object { $_.InterfaceIndex -eq $ifIdx } ^| Select-Object -First 1
>> "%PS_SNAP%" echo   $ips = @($allIps ^| Where-Object { $_.InterfaceIndex -eq $ifIdx })
>> "%PS_SNAP%" echo   $gw = ($allGws ^| Where-Object { $_.InterfaceIndex -eq $ifIdx } ^| Select-Object -First 1).NextHop
>> "%PS_SNAP%" echo   $dnsObj = $allDns ^| Where-Object { $_.InterfaceIndex -eq $ifIdx } ^| Select-Object -First 1
>> "%PS_SNAP%" echo   $dns = if ($dnsObj -and $dnsObj.ServerAddresses) { @($dnsObj.ServerAddresses) } else { @() }
>> "%PS_SNAP%" echo   $dhcpVal = if ($ipInterface) { $ipInterface.Dhcp.ToString() } else { 'Enabled' }
>> "%PS_SNAP%" echo   [PSCustomObject]@{ Name = $a.Name; Dhcp = $dhcpVal; IPs = @($ips ^| ForEach-Object { @{ IPAddress = $_.IPAddress; PrefixLength = $_.PrefixLength } }); Gateway = $gw; DnsServers = $dns }
>> "%PS_SNAP%" echo }
>> "%PS_SNAP%" echo ConvertTo-Json -InputObject @($state) -Depth 5 ^| Out-File -FilePath (Join-Path -Path $snapPath -ChildPath 'network_state.json') -Encoding UTF8
endlocal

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
setlocal DisableDelayedExpansion
> "%PS_IP%" echo $cSub = '%C_SUBHDR%'; $cBody = '%C_PURPLE%'; $cRst = '%C_RESET%'
>> "%PS_IP%" echo $adapters = @(Get-NetAdapter -ErrorAction SilentlyContinue ^| Where-Object { $_.InterfaceDescription -notlike '*Loopback*' })
>> "%PS_IP%" echo $allIps = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue)
>> "%PS_IP%" echo $allGws = @(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Sort-Object RouteMetric)
>> "%PS_IP%" echo $allDns = @(Get-DnsClientServerAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue)
>> "%PS_IP%" echo foreach ($a in $adapters) {
>> "%PS_IP%" echo   $ifIdx = $a.ifIndex
>> "%PS_IP%" echo   $ipObjs = @($allIps ^| Where-Object { $_.InterfaceIndex -eq $ifIdx })
>> "%PS_IP%" echo   $gwObj = $allGws ^| Where-Object { $_.InterfaceIndex -eq $ifIdx } ^| Select-Object -First 1
>> "%PS_IP%" echo   $dnsObj = $allDns ^| Where-Object { $_.InterfaceIndex -eq $ifIdx } ^| Select-Object -First 1
>> "%PS_IP%" echo   $ipStr = if ($ipObjs.Count -gt 0) { ($ipObjs ^| ForEach-Object { $_.IPAddress + '/' + $_.PrefixLength }) -join ', ' } else { 'None' }
>> "%PS_IP%" echo   $gwStr = if ($gwObj) { $gwObj.NextHop } else { 'None' }
>> "%PS_IP%" echo   $dnsStr = if ($dnsObj -and $dnsObj.ServerAddresses) { $dnsObj.ServerAddresses -join ', ' } else { 'None' }
>> "%PS_IP%" echo   Write-Host ($cSub + '[' + $a.Name + ']' + $cBody + '  MAC: ' + $a.MacAddress + $cRst)
>> "%PS_IP%" echo   Write-Host ($cBody + '   IPv4: ' + $ipStr + '   Gateway: ' + $gwStr + '   DNS: ' + $dnsStr + $cRst)
>> "%PS_IP%" echo   Write-Host ''
>> "%PS_IP%" echo }
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_IP%"
if exist "%PS_IP%" del /f /q "%PS_IP%" >nul 2>&1

echo %C_SUBHDR%--- Options ---%C_RESET%
echo.
echo %C_SUBHDR%[M] %C_PURPLE%More Info (Full ipconfig /all)%C_RESET%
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
setlocal DisableDelayedExpansion
> "%PS_HW%" echo $cSub = '%C_SUBHDR%'; $cBody = '%C_PURPLE%'; $cRst = '%C_RESET%'
>> "%PS_HW%" echo function Convert-QwMem([object]$val) {
>> "%PS_HW%" echo   if ($null -eq $val) { return [int64]0 }
>> "%PS_HW%" echo   if ($val -is [byte[]] -and $val.Length -ge 8) { return [BitConverter]::ToInt64($val, 0) }
>> "%PS_HW%" echo   try { return [int64]$val } catch { return [int64]0 }
>> "%PS_HW%" echo }
>> "%PS_HW%" echo Write-Host ($cSub + '--- Hardware Overview ---' + $cRst)
>> "%PS_HW%" echo Write-Host ''
>> "%PS_HW%" echo $os = Get-CimInstance Win32_OperatingSystem -Property Caption,OSArchitecture -ErrorAction SilentlyContinue
>> "%PS_HW%" echo $cpu = Get-CimInstance Win32_Processor -Property Name -ErrorAction SilentlyContinue ^| Select-Object -First 1
>> "%PS_HW%" echo $cs = Get-CimInstance Win32_ComputerSystem -Property Model,TotalPhysicalMemory -ErrorAction SilentlyContinue
>> "%PS_HW%" echo $mb = Get-CimInstance Win32_BaseBoard -Property Product -ErrorAction SilentlyContinue ^| Select-Object -First 1
>> "%PS_HW%" echo $mbDisplay = if ($mb -and $mb.Product) { $mb.Product.Trim() } elseif ($cs -and $cs.Model) { $cs.Model.Trim() } else { 'Unknown' }
>> "%PS_HW%" echo $ramGB = if ($cs -and $cs.TotalPhysicalMemory) { [math]::Round($cs.TotalPhysicalMemory / 1GB, 2) } else { 0 }
>> "%PS_HW%" echo $allGpus = @(Get-CimInstance Win32_VideoController -Property Name,VideoModeDescription,AdapterRAM,PNPDeviceID -ErrorAction SilentlyContinue)
>> "%PS_HW%" echo $gpus = @($allGpus ^| Where-Object { $_.Name -and $_.Name -notmatch 'Meta Virtual^|Microsoft Basic^|Microsoft Remote^|Parsec^|VirtualBox^|VMware^|Citrix^|TeamViewer^|AnyDesk^|Spacedesk^|Iriun^|OBS Virtual' })
>> "%PS_HW%" echo $activeGpu = $gpus ^| Where-Object { $_.VideoModeDescription -and [int64]$_.AdapterRAM -gt 0 } ^| Sort-Object { [int64]$_.AdapterRAM } -Descending ^| Select-Object -First 1
>> "%PS_HW%" echo if (-not $activeGpu) { $activeGpu = $gpus ^| Sort-Object { [int64]$_.AdapterRAM } -Descending ^| Select-Object -First 1 }
>> "%PS_HW%" echo if (-not $activeGpu) { $activeGpu = $allGpus ^| Select-Object -First 1 }
>> "%PS_HW%" echo $gpuDisplay = if ($activeGpu) { $activeGpu.Name } else { 'Unknown GPU' }
>> "%PS_HW%" echo $vramBytes = [int64]0
>> "%PS_HW%" echo if ($activeGpu) {
>> "%PS_HW%" echo   $regKeys = @(Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0*' -ErrorAction SilentlyContinue)
>> "%PS_HW%" echo   $regMatch = $regKeys ^| Where-Object { $_.DriverDesc -eq $activeGpu.Name -and (Convert-QwMem $_.'HardwareInformation.qwMemorySize') -gt 0 } ^| Select-Object -First 1
>> "%PS_HW%" echo   if (-not $regMatch -and $activeGpu.PNPDeviceID) { $regMatch = $regKeys ^| Where-Object { $_.MatchingDeviceId -and ($activeGpu.PNPDeviceID -like ($_.MatchingDeviceId + '*')) -and (Convert-QwMem $_.'HardwareInformation.qwMemorySize') -gt 0 } ^| Select-Object -First 1 }
>> "%PS_HW%" echo   if ($regMatch) { $vramBytes = Convert-QwMem $regMatch.'HardwareInformation.qwMemorySize' }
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
>> "%PS_HW%" echo $temps = Get-CimInstance -Namespace root/wmi -ClassName MSAcpi_ThermalZoneTemperature -Property InstanceName,CurrentTemperature -ErrorAction SilentlyContinue
>> "%PS_HW%" echo if ($temps) { foreach ($t in $temps) { $c = [math]::Round(($t.CurrentTemperature / 10) - 273.15, 1); Write-Host ($cSub + $t.InstanceName + ' : ' + $cBody + $c + ' C' + $cRst) } } else { Write-Host ($cBody + 'ACPI thermal sensors not exposed via WMI (run as Admin or use LibreHardwareMonitor/HWiNFO)' + $cRst) }
>> "%PS_HW%" echo Write-Host ''
>> "%PS_HW%" echo Write-Host ($cSub + '--- Storage Drives ^& Available Space ---' + $cRst)
>> "%PS_HW%" echo Write-Host ''
>> "%PS_HW%" echo $disks = Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3 OR DriveType=2' -Property DeviceID,Size,FreeSpace -ErrorAction SilentlyContinue
>> "%PS_HW%" echo foreach ($d in $disks) {
>> "%PS_HW%" echo   if ($d.Size -gt 0) {
>> "%PS_HW%" echo     $freePct = ($d.FreeSpace / $d.Size); $barLen = 20; $filled = [math]::Round($freePct * $barLen); $empty = $barLen - $filled
>> "%PS_HW%" echo     $bar = ('#' * $empty) + ('-' * $filled); $freeGB = [math]::Round($d.FreeSpace / 1GB, 1); $totGB = [math]::Round($d.Size / 1GB, 1); $pctInt = [math]::Round($freePct * 100)
>> "%PS_HW%" echo     Write-Host ($cSub + 'Drive ' + $d.DeviceID + ' : ' + $cBody + '[' + $bar + '] ' + $freeGB + ' GB / ' + $totGB + ' GB free (' + $pctInt + '%%)' + $cRst)
>> "%PS_HW%" echo   }
>> "%PS_HW%" echo }
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_HW%"
if exist "%PS_HW%" del /f /q "%PS_HW%" >nul 2>&1

echo.
echo %C_PINK%Press any key to return to Main Menu...%C_RESET%
pause >nul
goto MENU

:: ============================================================================
:: [3] ACTIVE SUBNET SWEEPER, OUI VENDOR LOOKUP & WAKE-ON-LAN (REPLACES ARP)
:: ============================================================================
:NET_DEVICES
set "SWEEP_CUSTOM_BASE="

:NET_DEVICES_RUN
cls
echo %C_HEADER%=== [3] NETWORK DEVICES SWEEPER (OUI ^& WAKE-ON-LAN) ===%C_RESET%
echo.
set "SWEEP_CACHE=%TEMP%\novanet_lan_hosts.txt"
if exist "%SWEEP_CACHE%" del /f /q "%SWEEP_CACHE%" >nul 2>&1
set "NOVANET_SUBNET_BASE=!SWEEP_CUSTOM_BASE!"
set "NOVANET_SWEEP_CACHE=%SWEEP_CACHE%"
set "NOVANET_FAV_FILE=%FAV_FILE%"

set "PS_ARP=%TEMP%\novanet_arp_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_ARP%" echo $esc = '%ESC%'; $cSub = '%C_SUBHDR%'; $cBody = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cYel = '%C_YELLOW%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cGry = '%C_DARK_GREY%'; $cRst = '%C_RESET%'
>> "%PS_ARP%" echo $customBase = "$env:NOVANET_SUBNET_BASE".Trim()
>> "%PS_ARP%" echo $cacheFile  = "$env:NOVANET_SWEEP_CACHE"
>> "%PS_ARP%" echo $favFile    = "$env:NOVANET_FAV_FILE"
>> "%PS_ARP%" echo $favLabels  = @{}
>> "%PS_ARP%" echo if ($favFile -and (Test-Path -LiteralPath $favFile)) {
>> "%PS_ARP%" echo   foreach ($fl in @(Get-Content -LiteralPath $favFile -ErrorAction SilentlyContinue)) {
>> "%PS_ARP%" echo     $fp = $fl -split '\^|'
>> "%PS_ARP%" echo     if ($fp.Count -ge 2 -and $fp[0] -and $fp[1] -and $fp[1] -ne '-' -and $fp[1] -ne 'Recent') { $favLabels[$fp[0]] = $fp[1] }
>> "%PS_ARP%" echo   }
>> "%PS_ARP%" echo }
>> "%PS_ARP%" echo function Update-SwPct { param([int]$pct, [string]$msg) $pCol = if ($pct -ge 91) { $cGrn } elseif ($pct -ge 34) { $cOrg } else { $cRed }; [Console]::Write($esc + '[2K' + $esc + '[1G' + $cBody + $msg + ' ' + $pCol + '[' + $pct + '%%]' + $cRst) }
>> "%PS_ARP%" echo $defRoute = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Sort-Object RouteMetric ^| Select-Object -First 1
>> "%PS_ARP%" echo $nic = $null; $localIp = ''; $localMac = ''; $gwIp = ''
>> "%PS_ARP%" echo if ($defRoute) {
>> "%PS_ARP%" echo   $gwIp = $defRoute.NextHop
>> "%PS_ARP%" echo   $nic = Get-NetAdapter -InterfaceIndex $defRoute.InterfaceIndex -ErrorAction SilentlyContinue
>> "%PS_ARP%" echo   $localIp = (Get-NetIPAddress -InterfaceIndex $defRoute.InterfaceIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue ^| Where-Object { $_.IPAddress -notlike '169.254.*' } ^| Select-Object -First 1).IPAddress
>> "%PS_ARP%" echo }
>> "%PS_ARP%" echo if (-not $localIp) {
>> "%PS_ARP%" echo   $upNic = Get-NetAdapter -ErrorAction SilentlyContinue ^| Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -notlike '*Loopback*' } ^| Select-Object -First 1
>> "%PS_ARP%" echo   if ($upNic) { $nic = $upNic; $localIp = (Get-NetIPAddress -InterfaceIndex $upNic.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue ^| Where-Object { $_.IPAddress -notlike '169.254.*' } ^| Select-Object -First 1).IPAddress }
>> "%PS_ARP%" echo }
>> "%PS_ARP%" echo if ($nic -and $nic.MacAddress) { $localMac = $nic.MacAddress.ToUpper().Replace(':','-') }
>> "%PS_ARP%" echo $base = ''
>> "%PS_ARP%" echo if ($customBase -match '^^(\d{1,3}\.\d{1,3}\.\d{1,3})(?:\.\d{1,3})?(?:/\d+)?$') { $base = $matches[1] }
>> "%PS_ARP%" echo elseif ($localIp -match '^^(\d+\.\d+\.\d+)\.\d+$') { $base = $matches[1] }
>> "%PS_ARP%" echo if (-not $base) { Write-Host ($cRed + '[!] Could not determine an active IPv4 /24 subnet to sweep.' + $cRst); exit 1 }
>> "%PS_ARP%" echo $nicLabel = if ($nic) { $nic.Name } else { 'Active Interface' }
>> "%PS_ARP%" echo $sweepMsg = 'Sweeping ' + $base + '.0/24 on ' + $nicLabel
>> "%PS_ARP%" echo Update-SwPct 5 $sweepMsg
>> "%PS_ARP%" echo $pingObjs = New-Object System.Collections.Generic.List[object]
>> "%PS_ARP%" echo $rttMap = @{}
>> "%PS_ARP%" echo $swTotal = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_ARP%" echo try {
>> "%PS_ARP%" echo   for ($i = 1; $i -le 254; $i++) {
>> "%PS_ARP%" echo     $tIp = $base + '.' + $i
>> "%PS_ARP%" echo     $p = New-Object System.Net.NetworkInformation.Ping
>> "%PS_ARP%" echo     $t = $null; try { $t = $p.SendPingAsync($tIp, 260) } catch {}
>> "%PS_ARP%" echo     $pingObjs.Add([PSCustomObject]@{ IP = $tIp; Ping = $p; Task = $t })
>> "%PS_ARP%" echo   }
>> "%PS_ARP%" echo   Update-SwPct 45 $sweepMsg
>> "%PS_ARP%" echo   $waitSw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_ARP%" echo   while ($waitSw.ElapsedMilliseconds -lt 420) {
>> "%PS_ARP%" echo     $doneCnt = 0
>> "%PS_ARP%" echo     foreach ($po in $pingObjs) { if (-not $po.Task -or $po.Task.IsCompleted) { $doneCnt++ } }
>> "%PS_ARP%" echo     $pctNow = 45 + [math]::Round(($doneCnt / 254.0) * 35)
>> "%PS_ARP%" echo     Update-SwPct $pctNow $sweepMsg
>> "%PS_ARP%" echo     if ($doneCnt -ge 254) { break }
>> "%PS_ARP%" echo     Start-Sleep -Milliseconds 30
>> "%PS_ARP%" echo   }
>> "%PS_ARP%" echo   foreach ($po in $pingObjs) {
>> "%PS_ARP%" echo     if ($po.Task -and $po.Task.Status -eq 'RanToCompletion' -and $po.Task.Result.Status -eq 'Success') {
>> "%PS_ARP%" echo       $rttMap[$po.IP] = [int]$po.Task.Result.RoundtripTime
>> "%PS_ARP%" echo     }
>> "%PS_ARP%" echo   }
>> "%PS_ARP%" echo } finally {
>> "%PS_ARP%" echo   foreach ($po in $pingObjs) { try { $po.Ping.Dispose() } catch {} }
>> "%PS_ARP%" echo }
>> "%PS_ARP%" echo Update-SwPct 85 ('Harvesting kernel ARP table ^& resolving hostnames on ' + $base + '.0/24')
>> "%PS_ARP%" echo $ouiMap = @{
>> "%PS_ARP%" echo   '00-1A-92'='ASUS';'04-D4-C4'='ASUS';'10-7B-44'='ASUS';'1C-87-2C'='ASUS';'2C-FD-A1'='ASUS';'30-5A-3A'='ASUS';'38-D5-47'='ASUS';'40-B0-76'='ASUS';'50-46-5D'='ASUS';'60-45-CB'='ASUS';'70-8B-CD'='ASUS';'AC-9E-17'='ASUS';'B0-6E-BF'='ASUS';'BC-EE-7B'='ASUS';'C8-7F-54'='ASUS';'D8-50-E6'='ASUS';'F0-2F-74'='ASUS';'F4-6D-04'='ASUS'
>> "%PS_ARP%" echo   '70-85-C2'='ASRock';'A8-A1-59'='ASRock';'BC-5F-F4'='ASRock';'D0-50-99'='ASRock'
>> "%PS_ARP%" echo   '18-C0-4D'='Gigabyte';'40-8D-5C'='Gigabyte';'50-E5-49'='Gigabyte';'74-D4-35'='Gigabyte';'94-DE-80'='Gigabyte';'B4-2E-99'='Gigabyte';'D8-BB-C1'='MSI';'00-D8-61'='MSI';'2C-F0-5D'='MSI';'30-9C-23'='MSI';'4C-CC-6A'='MSI';'D4-3D-7E'='MSI'
>> "%PS_ARP%" echo   '00-1B-21'='Intel';'00-21-5C'='Intel';'04-D3-B0'='Intel';'18-5E-0F'='Intel';'34-13-E8'='Intel';'3C-F0-11'='Intel';'48-51-B7'='Intel';'5C-C5-D4'='Intel';'68-05-CA'='Intel';'7C-B2-7D'='Intel';'80-86-F2'='Intel';'8C-EC-4B'='Dell';'A0-36-9F'='Intel';'B4-B6-86'='Intel';'C8-5B-76'='Lenovo';'D4-BE-D9'='Dell';'E4-54-E8'='Dell';'F8-75-A4'='Lenovo'
>> "%PS_ARP%" echo   '00-E0-4C'='Realtek';'00-0E-C6'='ASIX/USB';'1C-1B-0D'='Gigabyte';'28-D2-44'='Lenovo';'34-97-F6'='ASUS';'48-2A-E3'='Lenovo';'52-54-00'='QEMU/KVM';'00-0C-29'='VMware';'00-50-56'='VMware';'00-15-5D'='Hyper-V';'08-00-27'='VirtualBox'
>> "%PS_ARP%" echo   '00-17-88'='Philips Hue';'00-1E-68'='HP Inc.';'10-E7-C6'='HP Inc.';'3C-D9-2B'='HP Inc.';'48-BA-4E'='HP Inc.';'6C-C2-17'='HP Inc.';'94-57-A5'='HP Inc.';'A0-D3-C1'='HP Inc.';'C8-D3-FF'='HP Inc.';'D8-9E-F3'='Dell';'E0-D5-5E'='Giga-Byte';'F4-39-09'='HP Inc.'
>> "%PS_ARP%" echo   'B8-27-EB'='Raspberry Pi';'DC-A6-32'='Raspberry Pi';'E4-5F-01'='Raspberry Pi';'28-CD-C1'='Raspberry Pi';'D8-3A-DD'='Raspberry Pi';'2C-CF-67'='Raspberry Pi'
>> "%PS_ARP%" echo   '00-03-93'='Apple';'28-CF-E9'='Apple';'3C-15-C2'='Apple';'A4-83-E7'='Apple';'AC-BC-32'='Apple';'DC-A9-04'='Apple';'F0-18-98'='Apple'
>> "%PS_ARP%" echo   '00-11-32'='Synology';'24-5E-BE'='QNAP';'24-A4-3C'='Ubiquiti';'44-D9-E7'='Ubiquiti';'74-83-C2'='Ubiquiti';'80-2A-A8'='Ubiquiti';'F0-9F-C2'='Ubiquiti';'FC-EC-DA'='Ubiquiti'
>> "%PS_ARP%" echo   '14-CC-20'='TP-Link';'50-C7-BF'='TP-Link';'60-E3-27'='TP-Link';'7C-8B-CA'='TP-Link';'98-DA-C4'='TP-Link';'B0-BE-76'='TP-Link';'C0-25-E9'='TP-Link';'D8-07-B6'='TP-Link';'E8-94-F6'='TP-Link'
>> "%PS_ARP%" echo   '00-1F-33'='Netgear';'28-C6-8E'='Netgear';'A0-40-A0'='Netgear';'C4-04-15'='Netgear';'E0-46-9A'='Netgear';'48-F8-B3'='Linksys';'2C-30-33'='Netgear';'00-0C-42'='MikroTik';'48-8F-5A'='MikroTik';'D4-01-C3'='MikroTik'
>> "%PS_ARP%" echo   '24-0A-C4'='Espressif';'30-AE-A4'='Espressif';'7C-9E-BD'='Espressif';'A4-CF-12'='Espressif';'C8-C9-A3'='Espressif';'00-04-4B'='NVIDIA';'48-B0-2D'='NVIDIA';'B8-59-9F'='Mellanox';'00-25-90'='Supermicro';'AC-1F-6B'='Supermicro'
>> "%PS_ARP%" echo   '00-04-20'='Logitech';'00-19-C5'='Sony';'7C-BB-8A'='Nintendo';'CC-FB-65'='Nintendo';'74-40-BB'='LG';'3C-28-6D'='Google';'54-60-09'='Google';'F4-F5-D8'='Google';'00-12-FB'='Samsung';'88-32-9B'='Samsung';'CC-07-AB'='Samsung'
>> "%PS_ARP%" echo }
>> "%PS_ARP%" echo function Get-OuiVendor([string]$mac) {
>> "%PS_ARP%" echo   if (-not $mac -or $mac.Length -lt 8) { return 'Unknown' }
>> "%PS_ARP%" echo   $pfx = $mac.Substring(0,8).ToUpper()
>> "%PS_ARP%" echo   if ($ouiMap.ContainsKey($pfx)) { return $ouiMap[$pfx] }
>> "%PS_ARP%" echo   try { $b0 = [Convert]::ToInt32($mac.Substring(0,2), 16); if (($b0 -band 2) -ne 0) { return 'Private (Random)' } } catch {}
>> "%PS_ARP%" echo   return 'Unknown'
>> "%PS_ARP%" echo }
>> "%PS_ARP%" echo $hosts = @{}
>> "%PS_ARP%" echo if ($localIp -and $localIp.StartsWith($base + '.')) {
>> "%PS_ARP%" echo   $hosts[$localIp] = @{ IP = $localIp; MAC = $(if ($localMac) { $localMac } else { 'LOCAL-NIC' }); Rtt = 0; Tag = 'THIS PC' }
>> "%PS_ARP%" echo }
>> "%PS_ARP%" echo $neighbors = @(Get-NetNeighbor -AddressFamily IPv4 -ErrorAction SilentlyContinue ^| Where-Object { $_.IPAddress -like ($base + '.*') -and $_.LinkLayerAddress -and $_.LinkLayerAddress -ne '00-00-00-00-00-00' -and $_.LinkLayerAddress -ne 'FF-FF-FF-FF-FF-FF' -and $_.State -ne 'Unreachable' -and $_.State -ne 'Incomplete' })
>> "%PS_ARP%" echo foreach ($nb in $neighbors) {
>> "%PS_ARP%" echo   $ip = $nb.IPAddress; $mac = $nb.LinkLayerAddress.ToUpper().Replace(':','-')
>> "%PS_ARP%" echo   if ($ip.EndsWith('.255') -or $ip.EndsWith('.0')) { continue }
>> "%PS_ARP%" echo   $rttVal = if ($rttMap.ContainsKey($ip)) { $rttMap[$ip] } else { -1 }
>> "%PS_ARP%" echo   $tag = if ($ip -eq $gwIp) { 'GW' } elseif ($ip -eq $localIp) { 'THIS PC' } else { '' }
>> "%PS_ARP%" echo   if (-not $hosts.ContainsKey($ip)) { $hosts[$ip] = @{ IP = $ip; MAC = $mac; Rtt = $rttVal; Tag = $tag } }
>> "%PS_ARP%" echo }
>> "%PS_ARP%" echo foreach ($ip in $rttMap.Keys) {
>> "%PS_ARP%" echo   if (-not $hosts.ContainsKey($ip)) {
>> "%PS_ARP%" echo     $tag = if ($ip -eq $gwIp) { 'GW' } else { '' }
>> "%PS_ARP%" echo     $hosts[$ip] = @{ IP = $ip; MAC = 'N/A (Routed)'; Rtt = $rttMap[$ip]; Tag = $tag }
>> "%PS_ARP%" echo   }
>> "%PS_ARP%" echo }
>> "%PS_ARP%" echo $rows = New-Object System.Collections.Generic.List[object]
>> "%PS_ARP%" echo foreach ($k in $hosts.Keys) {
>> "%PS_ARP%" echo   $h = $hosts[$k]
>> "%PS_ARP%" echo   $dnsTask = $null; try { $dnsTask = [System.Net.Dns]::GetHostEntryAsync($h.IP) } catch {}
>> "%PS_ARP%" echo   $oct = $h.IP.Split('.') ^| ForEach-Object { ([int]$_).ToString('000') }
>> "%PS_ARP%" echo   $rows.Add([PSCustomObject]@{ SortKey = ($oct -join '.'); IP = $h.IP; MAC = $h.MAC; Rtt = $h.Rtt; Tag = $h.Tag; Vendor = (Get-OuiVendor $h.MAC); Task = $dnsTask })
>> "%PS_ARP%" echo }
>> "%PS_ARP%" echo $tasks = [System.Threading.Tasks.Task[]]@($rows ^| Where-Object { $null -ne $_.Task } ^| ForEach-Object { $_.Task })
>> "%PS_ARP%" echo if ($tasks.Count -gt 0) { try { [void][System.Threading.Tasks.Task]::WaitAll($tasks, 350) } catch {} }
>> "%PS_ARP%" echo $swTotal.Stop()
>> "%PS_ARP%" echo Update-SwPct 100 $sweepMsg
>> "%PS_ARP%" echo Write-Host ''; Write-Host ''
>> "%PS_ARP%" echo Write-Host ($cSub + '--- Active Hosts on ' + $cCyn + $base + '.0/24' + $cSub + ' (' + $rows.Count + ' discovered in ' + [math]::Round($swTotal.Elapsed.TotalSeconds, 2) + 's) ---' + $cRst)
>> "%PS_ARP%" echo Write-Host ''
>> "%PS_ARP%" echo if ($rows.Count -eq 0) { Write-Host ($cOrg + '[i] No live hosts responded on ' + $base + '.0/24.' + $cRst) } else {
>> "%PS_ARP%" echo   Write-Host ($cSub + ('{0,-5} {1,-16} {2,-19} {3,-8} {4,-20} {5}' -f 'ID','IPAddress','MAC','RTT','Vendor','Hostname') + $cRst)
>> "%PS_ARP%" echo   $id = 0; $cacheOut = New-Object System.Collections.Generic.List[string]
>> "%PS_ARP%" echo   foreach ($r in ($rows ^| Sort-Object SortKey)) {
>> "%PS_ARP%" echo     $id++
>> "%PS_ARP%" echo     $resolved = $false; $hostName = 'Unknown'
>> "%PS_ARP%" echo     if ($favLabels.ContainsKey($r.IP)) { $hostName = $favLabels[$r.IP]; $resolved = $true }
>> "%PS_ARP%" echo     elseif ($r.Tag -eq 'THIS PC') { $hostName = $env:COMPUTERNAME; $resolved = $true }
>> "%PS_ARP%" echo     elseif ($r.Task -and $r.Task.Status -eq 'RanToCompletion' -and $r.Task.Result.HostName) { $hostName = $r.Task.Result.HostName; $resolved = $true }
>> "%PS_ARP%" echo     $dispHost = $hostName
>> "%PS_ARP%" echo     if ($r.Tag) { $dispHost = $dispHost + ' [' + $r.Tag + ']' }
>> "%PS_ARP%" echo     $rttStr = if ($r.Rtt -lt 0) { 'ARP' } elseif ($r.Rtt -eq 0) { '^<1 ms' } else { $r.Rtt.ToString() + ' ms' }
>> "%PS_ARP%" echo     $rttCol = if ($r.Rtt -lt 0) { $cYel } elseif ($r.Rtt -lt 50) { $cGrn } else { $cOrg }
>> "%PS_ARP%" echo     $vCol = if ($r.Vendor -eq 'Private (Random)') { $cYel } elseif ($r.Vendor -eq 'Unknown') { $cGry } else { $cCyn }
>> "%PS_ARP%" echo     $hCol = if ($resolved) { $cGrn } else { $cRed }
>> "%PS_ARP%" echo     $vTrim = if ($r.Vendor.Length -gt 19) { $r.Vendor.Substring(0,19) } else { $r.Vendor }
>> "%PS_ARP%" echo     Write-Host ($cSub + ('[{0}]' -f $id).PadRight(5) + ' ' + $cBody + ('{0,-16} {1,-19} ' -f $r.IP, $r.MAC) + $rttCol + ('{0,-8} ' -f $rttStr) + $vCol + ('{0,-20} ' -f $vTrim) + $hCol + $dispHost + $cRst)
>> "%PS_ARP%" echo     $cleanLbl = if ($resolved) { $hostName } elseif ($r.Tag) { $r.Tag } else { $r.Vendor }
>> "%PS_ARP%" echo     $tagOut = if ($r.Tag) { $r.Tag } else { '-' }
>> "%PS_ARP%" echo     $cacheOut.Add(($id.ToString() + '^|' + $r.IP + '^|' + $r.MAC + '^|' + $cleanLbl + '^|' + $base + '.255^|' + $rttStr + '^|' + $r.Vendor + '^|' + $tagOut))
>> "%PS_ARP%" echo   }
>> "%PS_ARP%" echo   [System.IO.File]::WriteAllLines($cacheFile, $cacheOut)
>> "%PS_ARP%" echo }
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_ARP%"
if exist "%PS_ARP%" del /f /q "%PS_ARP%" >nul 2>&1
set "NOVANET_SUBNET_BASE="
set "NOVANET_SWEEP_CACHE="
set "NOVANET_FAV_FILE="

:NET_DEV_ACTIONS
echo.
echo %C_SUBHDR%--- Subnet Sweeper Actions ---%C_RESET%
echo.
echo %C_SUBHDR%[V] %C_PURPLE%Visual ASCII Network Map (Topology View with Device Icons)%C_RESET%
echo %C_SUBHDR%[D] %C_PURPLE%Deep Host Fingerprint (Nmap-Style: NBNS, mDNS, OS TTL, Ports ^& Banners)%C_RESET%
echo %C_SUBHDR%[F] %C_PURPLE%Save Discovered Host to Favorites (Pins IP + Label + MAC)%C_RESET%
echo %C_SUBHDR%[W] %C_PURPLE%Send Wake-on-LAN (WoL) Magic Packet (By ID, Favorite, or MAC)%C_RESET%
echo %C_SUBHDR%[R] %C_PURPLE%Re-run Active /24 Subnet Sweep%C_RESET%
echo %C_SUBHDR%[S] %C_PURPLE%Sweep Custom /24 Subnet (e.g. 192.168.1 or 10.0.0)%C_RESET%
echo %C_PINK%[B] Back to main menu%C_RESET%
echo.
<nul set /p "=%C_INPUT%Press [V/D/F/W/R/S/B]: "
choice /c VDFWRSB /n >nul
set "ND_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%ND_RC%"=="7" (
  if exist "%SWEEP_CACHE%" del /f /q "%SWEEP_CACHE%" >nul 2>&1
  goto MENU
)
if "%ND_RC%"=="1" goto NET_DEV_MAP
if "%ND_RC%"=="2" goto NET_DEV_DEEP
if "%ND_RC%"=="5" goto NET_DEVICES_RUN
if "%ND_RC%"=="6" goto NET_DEV_CUSTOM_SUBNET
if "%ND_RC%"=="3" goto NET_DEV_SAVE_FAV
if "%ND_RC%"=="4" goto NET_DEV_WOL
goto NET_DEV_ACTIONS

:NET_DEV_DEEP
if not exist "%SWEEP_CACHE%" (
  call :PRINT_ERR "No sweep data cached yet. Run a sweep first."
  goto NET_DEV_ACTIONS
)
echo.
<nul set /p "=%C_INPUT%Enter Host ID # to deep-fingerprint (Enter for ALL discovered hosts, B to cancel): "
set "DP_ID="
set /p "DP_ID="
<nul set /p "=%C_RESET%"
if defined DP_ID set "DP_ID=!DP_ID:"=!"
if /I "!DP_ID!"=="B" goto NET_DEV_ACTIONS

set "NOVANET_DEEP_ID=!DP_ID!"
set "NOVANET_SWEEP_CACHE=%SWEEP_CACHE%"
set "NOVANET_FAV_FILE=%FAV_FILE%"
echo.
set "PS_DEEP=%TEMP%\novanet_deep_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_DEEP%" echo $esc = '%ESC%'; $cHdr = '%C_HEADER%'; $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cYel = '%C_YELLOW%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cGry = '%C_DARK_GREY%'; $cRst = '%C_RESET%'
>> "%PS_DEEP%" echo $targetId  = "$env:NOVANET_DEEP_ID".Trim()
>> "%PS_DEEP%" echo $cacheFile = "$env:NOVANET_SWEEP_CACHE"
>> "%PS_DEEP%" echo $favFile   = "$env:NOVANET_FAV_FILE"
>> "%PS_DEEP%" echo function Update-DpPct { param([int]$pct, [string]$msg) $pCol = if ($pct -ge 91) { $cGrn } elseif ($pct -ge 34) { $cOrg } else { $cRed }; [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + $msg + ' ' + $pCol + '[' + $pct + '%%]' + $cRst) }
>> "%PS_DEEP%" echo function Get-NbnsName([string]$ip) {
>> "%PS_DEEP%" echo   $u = New-Object System.Net.Sockets.UdpClient
>> "%PS_DEEP%" echo   try {
>> "%PS_DEEP%" echo     $u.Client.ReceiveTimeout = 280
>> "%PS_DEEP%" echo     [byte[]]$q = @(0xA1,0xB2,0x00,0x00,0x00,0x01,0x00,0x00,0x00,0x00,0x00,0x00,0x20,0x43,0x4B) + (@(0x41)*30) + @(0x00,0x00,0x21,0x00,0x01)
>> "%PS_DEEP%" echo     [void]$u.Send($q, $q.Length, $ip, 137)
>> "%PS_DEEP%" echo     $ep = New-Object System.Net.IPEndPoint([System.Net.IPAddress]::Any, 0)
>> "%PS_DEEP%" echo     $resp = $u.Receive([ref]$ep)
>> "%PS_DEEP%" echo     if ($resp.Length -gt 57) {
>> "%PS_DEEP%" echo       $cnt = [int]$resp[56]
>> "%PS_DEEP%" echo       for ($i = 0; $i -lt $cnt; $i++) {
>> "%PS_DEEP%" echo         $off = 57 + ($i * 18)
>> "%PS_DEEP%" echo         if (($off + 18) -gt $resp.Length) { break }
>> "%PS_DEEP%" echo         $nbType = $resp[$off + 15]; $flags = $resp[$off + 16]
>> "%PS_DEEP%" echo         if ($nbType -eq 0x00 -and (($flags -band 0x80) -eq 0)) {
>> "%PS_DEEP%" echo           $nm = ([System.Text.Encoding]::ASCII.GetString($resp, $off, 15)).Trim()
>> "%PS_DEEP%" echo           if ($nm) { return $nm }
>> "%PS_DEEP%" echo         }
>> "%PS_DEEP%" echo       }
>> "%PS_DEEP%" echo     }
>> "%PS_DEEP%" echo   } catch {} finally { $u.Close() }
>> "%PS_DEEP%" echo   return ''
>> "%PS_DEEP%" echo }
>> "%PS_DEEP%" echo function Read-DnsName([byte[]]$buf, [int]$offset) {
>> "%PS_DEEP%" echo   $parts = New-Object System.Collections.Generic.List[string]
>> "%PS_DEEP%" echo   $pos = $offset; $jumps = 0
>> "%PS_DEEP%" echo   while ($pos -lt $buf.Length -and $jumps -lt 10) {
>> "%PS_DEEP%" echo     $len = [int]$buf[$pos]
>> "%PS_DEEP%" echo     if ($len -eq 0) { break }
>> "%PS_DEEP%" echo     if (($len -band 0xC0) -eq 0xC0) {
>> "%PS_DEEP%" echo       if (($pos + 1) -ge $buf.Length) { break }
>> "%PS_DEEP%" echo       $pos = (($len -band 0x3F) -shl 8) -bor [int]$buf[$pos + 1]; $jumps++; continue
>> "%PS_DEEP%" echo     }
>> "%PS_DEEP%" echo     if (($pos + 1 + $len) -gt $buf.Length) { break }
>> "%PS_DEEP%" echo     $parts.Add([System.Text.Encoding]::ASCII.GetString($buf, $pos + 1, $len))
>> "%PS_DEEP%" echo     $pos += (1 + $len)
>> "%PS_DEEP%" echo   }
>> "%PS_DEEP%" echo   return ($parts -join '.')
>> "%PS_DEEP%" echo }
>> "%PS_DEEP%" echo function Get-MdnsName([string]$ip) {
>> "%PS_DEEP%" echo   $u = New-Object System.Net.Sockets.UdpClient
>> "%PS_DEEP%" echo   try {
>> "%PS_DEEP%" echo     $u.Client.ReceiveTimeout = 280
>> "%PS_DEEP%" echo     $oct = $ip.Split('.'); [Array]::Reverse($oct)
>> "%PS_DEEP%" echo     $labels = @($oct) + @('in-addr','arpa')
>> "%PS_DEEP%" echo     $pkt = New-Object System.Collections.Generic.List[byte]
>> "%PS_DEEP%" echo     foreach ($b in @(0x00,0x00,0x00,0x00,0x00,0x01,0x00,0x00,0x00,0x00,0x00,0x00)) { $pkt.Add([byte]$b) }
>> "%PS_DEEP%" echo     foreach ($lb in $labels) {
>> "%PS_DEEP%" echo       $bs = [System.Text.Encoding]::ASCII.GetBytes($lb)
>> "%PS_DEEP%" echo       $pkt.Add([byte]$bs.Length); foreach ($b in $bs) { $pkt.Add($b) }
>> "%PS_DEEP%" echo     }
>> "%PS_DEEP%" echo     foreach ($b in @(0x00,0x00,0x0C,0x00,0x01)) { $pkt.Add([byte]$b) }
>> "%PS_DEEP%" echo     [void]$u.Send($pkt.ToArray(), $pkt.Count, $ip, 5353)
>> "%PS_DEEP%" echo     $ep = New-Object System.Net.IPEndPoint([System.Net.IPAddress]::Any, 0)
>> "%PS_DEEP%" echo     $resp = $u.Receive([ref]$ep)
>> "%PS_DEEP%" echo     if ($resp.Length -gt 12) {
>> "%PS_DEEP%" echo       $anCount = ([int]$resp[6] -shl 8) -bor [int]$resp[7]
>> "%PS_DEEP%" echo       if ($anCount -gt 0) {
>> "%PS_DEEP%" echo         $pos = 12
>> "%PS_DEEP%" echo         while ($pos -lt $resp.Length -and $resp[$pos] -ne 0) {
>> "%PS_DEEP%" echo           if (($resp[$pos] -band 0xC0) -eq 0xC0) { $pos += 2; break }
>> "%PS_DEEP%" echo           $pos += (1 + [int]$resp[$pos])
>> "%PS_DEEP%" echo         }
>> "%PS_DEEP%" echo         if ($pos -lt $resp.Length -and $resp[$pos] -eq 0) { $pos++ }
>> "%PS_DEEP%" echo         $pos += 4
>> "%PS_DEEP%" echo         if (($pos + 12) -lt $resp.Length) {
>> "%PS_DEEP%" echo           if (($resp[$pos] -band 0xC0) -eq 0xC0) { $pos += 2 } else { while ($pos -lt $resp.Length -and $resp[$pos] -ne 0) { $pos += (1 + [int]$resp[$pos]) }; $pos++ }
>> "%PS_DEEP%" echo           if (($pos + 10) -lt $resp.Length) {
>> "%PS_DEEP%" echo             $nm = Read-DnsName $resp ($pos + 10)
>> "%PS_DEEP%" echo             if ($nm) { return $nm }
>> "%PS_DEEP%" echo           }
>> "%PS_DEEP%" echo         }
>> "%PS_DEEP%" echo       }
>> "%PS_DEEP%" echo     }
>> "%PS_DEEP%" echo   } catch {} finally { $u.Close() }
>> "%PS_DEEP%" echo   return ''
>> "%PS_DEEP%" echo }
>> "%PS_DEEP%" echo function Get-SshBanner([string]$ip) {
>> "%PS_DEEP%" echo   $t = New-Object System.Net.Sockets.TcpClient
>> "%PS_DEEP%" echo   try {
>> "%PS_DEEP%" echo     $iar = $t.BeginConnect($ip, 22, $null, $null)
>> "%PS_DEEP%" echo     if ($iar.AsyncWaitHandle.WaitOne(350, $false) -and $t.Connected) {
>> "%PS_DEEP%" echo       $t.EndConnect($iar); $s = $t.GetStream(); $s.ReadTimeout = 400
>> "%PS_DEEP%" echo       $b = New-Object byte[] 256; $n = $s.Read($b, 0, $b.Length)
>> "%PS_DEEP%" echo       if ($n -gt 0) { return (([System.Text.Encoding]::ASCII.GetString($b, 0, $n)) -split "`r?`n")[0].Trim() }
>> "%PS_DEEP%" echo     }
>> "%PS_DEEP%" echo   } catch {} finally { $t.Close() }
>> "%PS_DEEP%" echo   return ''
>> "%PS_DEEP%" echo }
>> "%PS_DEEP%" echo function Get-HttpHint([string]$ip, [int]$port) {
>> "%PS_DEEP%" echo   $t = New-Object System.Net.Sockets.TcpClient
>> "%PS_DEEP%" echo   try {
>> "%PS_DEEP%" echo     $iar = $t.BeginConnect($ip, $port, $null, $null)
>> "%PS_DEEP%" echo     if ($iar.AsyncWaitHandle.WaitOne(350, $false) -and $t.Connected) {
>> "%PS_DEEP%" echo       $t.EndConnect($iar); $s = $t.GetStream(); $s.ReadTimeout = 450
>> "%PS_DEEP%" echo       $req = [System.Text.Encoding]::ASCII.GetBytes("GET / HTTP/1.0`r`nHost: $ip`r`nConnection: close`r`n`r`n")
>> "%PS_DEEP%" echo       $s.Write($req, 0, $req.Length)
>> "%PS_DEEP%" echo       $b = New-Object byte[] 2048; $n = $s.Read($b, 0, $b.Length)
>> "%PS_DEEP%" echo       if ($n -gt 0) {
>> "%PS_DEEP%" echo         $txt = [System.Text.Encoding]::ASCII.GetString($b, 0, $n)
>> "%PS_DEEP%" echo         $title = ''; $srv = ''
>> "%PS_DEEP%" echo         $lt = [string][char]60; $gt = [string][char]62
>> "%PS_DEEP%" echo         if ($txt -match ('(?is)' + $lt + 'title[^^' + $gt + ']*' + $gt + '([^^' + $lt + ']+)' + $lt + '/title' + $gt)) { $title = ($matches[1] -replace '\s+', ' ').Trim() }
>> "%PS_DEEP%" echo         if ($txt -match '(?im)^Server:\s*([^\r\n]+)') { $srv = $matches[1].Trim() }
>> "%PS_DEEP%" echo         if ($title -and $title.Length -gt 28) { $title = $title.Substring(0,28) }
>> "%PS_DEEP%" echo         if ($title) { return $title } elseif ($srv) { return $srv }
>> "%PS_DEEP%" echo       }
>> "%PS_DEEP%" echo     }
>> "%PS_DEEP%" echo   } catch {} finally { $t.Close() }
>> "%PS_DEEP%" echo   return ''
>> "%PS_DEEP%" echo }
>> "%PS_DEEP%" echo $allLines = @(Get-Content -LiteralPath $cacheFile -ErrorAction SilentlyContinue)
>> "%PS_DEEP%" echo $targets = New-Object System.Collections.Generic.List[object]
>> "%PS_DEEP%" echo foreach ($ln in $allLines) {
>> "%PS_DEEP%" echo   $p = $ln -split '\^|'
>> "%PS_DEEP%" echo   if ($p.Count -lt 5) { continue }
>> "%PS_DEEP%" echo   if ($targetId -and $p[0] -ne $targetId) { continue }
>> "%PS_DEEP%" echo   $targets.Add([PSCustomObject]@{ ID = $p[0]; IP = $p[1]; MAC = $p[2]; Label = $p[3]; Bcast = $p[4]; Rtt = $(if($p.Count -ge 6){$p[5]}else{'ARP'}); Vendor = $(if($p.Count -ge 7){$p[6]}else{'Unknown'}); Tag = $(if($p.Count -ge 8){$p[7]}else{'-'}) })
>> "%PS_DEEP%" echo }
>> "%PS_DEEP%" echo if ($targets.Count -eq 0) { Write-Host ($cRed + '[!] Host ID not found in sweep cache.' + $cRst); exit 1 }
>> "%PS_DEEP%" echo $probePorts = @(22,53,80,135,443,445,548,631,3389,5555,7000,8008,8080,8188,9100,11434,62078)
>> "%PS_DEEP%" echo $results = New-Object System.Collections.Generic.List[object]
>> "%PS_DEEP%" echo $enrichedMap = @{}
>> "%PS_DEEP%" echo $idx = 0; $tot = $targets.Count
>> "%PS_DEEP%" echo $pinger = New-Object System.Net.NetworkInformation.Ping
>> "%PS_DEEP%" echo try {
>> "%PS_DEEP%" echo   foreach ($h in $targets) {
>> "%PS_DEEP%" echo     $idx++; Update-DpPct ([math]::Min([math]::Round(($idx / $tot) * 90), 95)) ('Deep fingerprinting ' + $h.IP + ' (' + $idx + '/' + $tot + ')')
>> "%PS_DEEP%" echo     $ttl = -1
>> "%PS_DEEP%" echo     try { $pr = $pinger.Send($h.IP, 300); if ($pr.Status -eq 'Success' -and $pr.Options) { $ttl = $pr.Options.Ttl } } catch {}
>> "%PS_DEEP%" echo     $nbName = Get-NbnsName $h.IP
>> "%PS_DEEP%" echo     $mdnsName = Get-MdnsName $h.IP
>> "%PS_DEEP%" echo     $openPorts = New-Object System.Collections.Generic.List[int]
>> "%PS_DEEP%" echo     $pTasks = foreach ($pt in $probePorts) {
>> "%PS_DEEP%" echo       $tc = New-Object System.Net.Sockets.TcpClient
>> "%PS_DEEP%" echo       $iar = $null; try { $iar = $tc.BeginConnect($h.IP, $pt, $null, $null) } catch {}
>> "%PS_DEEP%" echo       [PSCustomObject]@{ Port = $pt; Client = $tc; Handle = $iar }
>> "%PS_DEEP%" echo     }
>> "%PS_DEEP%" echo     $wSw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_DEEP%" echo     while ($wSw.ElapsedMilliseconds -lt 260) {
>> "%PS_DEEP%" echo       $pend = $false; foreach ($t in $pTasks) { if ($t.Handle -and -not $t.Handle.IsCompleted) { $pend = $true; break } }
>> "%PS_DEEP%" echo       if (-not $pend) { break }; Start-Sleep -Milliseconds 15
>> "%PS_DEEP%" echo     }
>> "%PS_DEEP%" echo     foreach ($t in $pTasks) {
>> "%PS_DEEP%" echo       try { if ($t.Handle -and $t.Handle.IsCompleted -and $t.Client.Connected) { $t.Client.EndConnect($t.Handle); $openPorts.Add($t.Port) } } catch {} finally { $t.Client.Close() }
>> "%PS_DEEP%" echo     }
>> "%PS_DEEP%" echo     $sshBan = if ($openPorts -contains 22) { Get-SshBanner $h.IP } else { '' }
>> "%PS_DEEP%" echo     $httpHint = if ($openPorts -contains 80) { Get-HttpHint $h.IP 80 } elseif ($openPorts -contains 8080) { Get-HttpHint $h.IP 8080 } else { '' }
>> "%PS_DEEP%" echo     $osGuess = 'Unknown OS'
>> "%PS_DEEP%" echo     if ($openPorts -contains 62078) { $osGuess = 'Apple iOS (iPhone/iPad)' }
>> "%PS_DEEP%" echo     elseif (($openPorts -contains 445 -or $openPorts -contains 135 -or $openPorts -contains 3389) -or ($ttl -ge 100 -and $ttl -le 128)) { $osGuess = 'Windows PC' }
>> "%PS_DEEP%" echo     elseif ($openPorts -contains 548 -or $openPorts -contains 7000) { $osGuess = 'Apple macOS / AirPlay' }
>> "%PS_DEEP%" echo     elseif ($openPorts -contains 8008 -or $openPorts -contains 5555) { $osGuess = 'Android / Google Cast' }
>> "%PS_DEEP%" echo     elseif ($openPorts -contains 9100 -or $openPorts -contains 631) { $osGuess = 'Network Printer' }
>> "%PS_DEEP%" echo     elseif ($openPorts -contains 11434 -or $openPorts -contains 8188) { $osGuess = 'Local AI Server / Rig' }
>> "%PS_DEEP%" echo     elseif ($sshBan -match 'Ubuntu^|Debian^|Kali^|Raspbian') { $osGuess = 'Linux (' + $matches[0] + ')' }
>> "%PS_DEEP%" echo     elseif ($openPorts -contains 53 -and ($openPorts -contains 80 -or $openPorts -contains 443)) { $osGuess = 'Router / Gateway' }
>> "%PS_DEEP%" echo     elseif ($ttl -ge 40 -and $ttl -le 64) { $osGuess = if ($h.Vendor -eq 'Private (Random)') { 'Mobile (iOS / Android)' } else { 'Linux / Embedded' } }
>> "%PS_DEEP%" echo     elseif ($ttl -ge 200) { $osGuess = 'Network Appliance' }
>> "%PS_DEEP%" echo     elseif ($h.Vendor -eq 'Private (Random)') { $osGuess = 'Mobile (Randomized MAC)' }
>> "%PS_DEEP%" echo     $bestName = $h.Label
>> "%PS_DEEP%" echo     if ($bestName -eq 'Unknown' -or $bestName -eq 'Private (Random)') {
>> "%PS_DEEP%" echo       if ($nbName) { $bestName = $nbName }
>> "%PS_DEEP%" echo       elseif ($mdnsName) { $bestName = $mdnsName }
>> "%PS_DEEP%" echo       elseif ($httpHint) { $bestName = $httpHint }
>> "%PS_DEEP%" echo     }
>> "%PS_DEEP%" echo     $enrichedMap[$h.IP] = @{ Name = $bestName; Os = $osGuess }
>> "%PS_DEEP%" echo     $portStr = if ($openPorts.Count -gt 0) { ($openPorts -join ',') } else { 'None / Filtered' }
>> "%PS_DEEP%" echo     $ttlStr = if ($ttl -gt 0) { $ttl.ToString() } else { '-' }
>> "%PS_DEEP%" echo     $extra = @()
>> "%PS_DEEP%" echo     if ($nbName) { $extra += ('NBNS:' + $nbName) }
>> "%PS_DEEP%" echo     if ($mdnsName) { $extra += ('mDNS:' + $mdnsName) }
>> "%PS_DEEP%" echo     if ($sshBan) { $extra += $sshBan }
>> "%PS_DEEP%" echo     if ($httpHint) { $extra += ('HTTP:' + $httpHint) }
>> "%PS_DEEP%" echo     $results.Add([PSCustomObject]@{ ID = $h.ID; IP = $h.IP; Name = $bestName; TTL = $ttlStr; OS = $osGuess; Ports = $portStr; Extra = ($extra -join ' ^| ') })
>> "%PS_DEEP%" echo   }
>> "%PS_DEEP%" echo } finally { $pinger.Dispose() }
>> "%PS_DEEP%" echo Update-DpPct 100 ('Deep fingerprint complete (' + $results.Count + ' host(s) analyzed)')
>> "%PS_DEEP%" echo Write-Host ''; Write-Host ''
>> "%PS_DEEP%" echo Write-Host ($cSub + '--- Deep Host Fingerprint Results (NBNS / mDNS / TTL / Service Banners) ---' + $cRst)
>> "%PS_DEEP%" echo Write-Host ''
>> "%PS_DEEP%" echo Write-Host ($cSub + ('{0,-5} {1,-16} {2,-20} {3,-5} {4,-24} {5}' -f 'ID','IPAddress','DiscoveredName','TTL','OS / Device Guess','OpenPorts') + $cRst)
>> "%PS_DEEP%" echo foreach ($r in $results) {
>> "%PS_DEEP%" echo   $nCol = if ($r.Name -eq 'Unknown' -or $r.Name -eq 'Private (Random)') { $cRed } else { $cGrn }
>> "%PS_DEEP%" echo   $oCol = if ($r.OS -eq 'Unknown OS') { $cOrg } else { $cCyn }
>> "%PS_DEEP%" echo   $nTrim = if ($r.Name.Length -gt 19) { $r.Name.Substring(0,19) } else { $r.Name }
>> "%PS_DEEP%" echo   $oTrim = if ($r.OS.Length -gt 23) { $r.OS.Substring(0,23) } else { $r.OS }
>> "%PS_DEEP%" echo   Write-Host ($cSub + ('[{0}]' -f $r.ID).PadRight(5) + ' ' + $cPur + ('{0,-16} ' -f $r.IP) + $nCol + ('{0,-20} ' -f $nTrim) + $cYel + ('{0,-5} ' -f $r.TTL) + $oCol + ('{0,-24} ' -f $oTrim) + $cGrn + $r.Ports + $cRst)
>> "%PS_DEEP%" echo   if ($r.Extra) { Write-Host ($cGry + '      +-- ' + $r.Extra + $cRst) }
>> "%PS_DEEP%" echo }
>> "%PS_DEEP%" echo $updatedCache = New-Object System.Collections.Generic.List[string]
>> "%PS_DEEP%" echo foreach ($ln in $allLines) {
>> "%PS_DEEP%" echo   $p = $ln -split '\^|'
>> "%PS_DEEP%" echo   if ($p.Count -ge 8 -and $enrichedMap.ContainsKey($p[1])) {
>> "%PS_DEEP%" echo     $e = $enrichedMap[$p[1]]
>> "%PS_DEEP%" echo     if ($e.Name -and $e.Name -ne 'Unknown') { $p[3] = $e.Name }
>> "%PS_DEEP%" echo     if ($p[6] -eq 'Unknown' -and $e.Os -ne 'Unknown OS') { $p[6] = $e.Os }
>> "%PS_DEEP%" echo     $updatedCache.Add(($p -join '^|'))
>> "%PS_DEEP%" echo   } else { $updatedCache.Add($ln) }
>> "%PS_DEEP%" echo }
>> "%PS_DEEP%" echo if ($updatedCache.Count -gt 0) { [System.IO.File]::WriteAllLines($cacheFile, $updatedCache) }
>> "%PS_DEEP%" echo Write-Host ''
>> "%PS_DEEP%" echo Write-Host ($cGry + '[i] Sweep cache enriched! Press [V] to view updated icons ^& names on the Visual Map, or [F] to pin to Favorites.' + $cRst)
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_DEEP%"
if exist "%PS_DEEP%" del /f /q "%PS_DEEP%" >nul 2>&1
set "NOVANET_DEEP_ID="
set "NOVANET_SWEEP_CACHE="
set "NOVANET_FAV_FILE="
goto NET_DEV_ACTIONS

:NET_DEV_MAP
if not exist "%SWEEP_CACHE%" (
  call :PRINT_ERR "No sweep data cached yet. Run a sweep first."
  goto NET_DEV_ACTIONS
)
cls
echo %C_HEADER%=== [3] VISUAL ASCII NETWORK TOPOLOGY MAP ===%C_RESET%
echo.
set "NOVANET_SWEEP_CACHE=%SWEEP_CACHE%"
set "NOVANET_FAV_FILE=%FAV_FILE%"
set "PS_MAP=%TEMP%\novanet_map_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_MAP%" echo $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cYel = '%C_YELLOW%'; $cOrg = '%C_ORANGE%'; $cGry = '%C_DARK_GREY%'; $cRst = '%C_RESET%'
>> "%PS_MAP%" echo $cacheFile = "$env:NOVANET_SWEEP_CACHE"
>> "%PS_MAP%" echo $favFile   = "$env:NOVANET_FAV_FILE"
>> "%PS_MAP%" echo $favLabels = @{}
>> "%PS_MAP%" echo if ($favFile -and (Test-Path -LiteralPath $favFile)) {
>> "%PS_MAP%" echo   foreach ($fl in @(Get-Content -LiteralPath $favFile -ErrorAction SilentlyContinue)) {
>> "%PS_MAP%" echo     $fp = $fl -split '\^|'
>> "%PS_MAP%" echo     if ($fp.Count -ge 2 -and $fp[0] -and $fp[1] -and $fp[1] -ne '-' -and $fp[1] -ne 'Recent') { $favLabels[$fp[0]] = $fp[1] }
>> "%PS_MAP%" echo   }
>> "%PS_MAP%" echo }
>> "%PS_MAP%" echo $nodes = New-Object System.Collections.Generic.List[object]
>> "%PS_MAP%" echo foreach ($ln in @(Get-Content -LiteralPath $cacheFile -ErrorAction SilentlyContinue)) {
>> "%PS_MAP%" echo   $p = $ln -split '\^|'
>> "%PS_MAP%" echo   if ($p.Count -lt 5) { continue }
>> "%PS_MAP%" echo   $id = $p[0]; $ip = $p[1]; $mac = $p[2]; $lbl = $p[3]
>> "%PS_MAP%" echo   $rtt = if ($p.Count -ge 6) { $p[5] } else { 'ARP' }
>> "%PS_MAP%" echo   $vnd = if ($p.Count -ge 7) { $p[6] } else { 'Unknown' }
>> "%PS_MAP%" echo   $tag = if ($p.Count -ge 8 -and $p[7] -ne '-') { $p[7] } else { '' }
>> "%PS_MAP%" echo   if ($favLabels.ContainsKey($ip)) { $lbl = $favLabels[$ip] }
>> "%PS_MAP%" echo   $low = ($lbl + ' ' + $vnd).ToLower()
>> "%PS_MAP%" echo   $kind = 'UNKNOWN'
>> "%PS_MAP%" echo   if ($tag -eq 'GW') { $kind = 'ROUTER' }
>> "%PS_MAP%" echo   elseif ($tag -eq 'THIS PC' -or $low -match 'desktop^|tower^|workstation^|ax-01^|\bpc\b') { $kind = 'PC' }
>> "%PS_MAP%" echo   elseif ($low -match 'laptop^|probook^|thinkpad^|macbook^|notebook^|ax-03^|hp inc^|lenovo^|dell') { $kind = 'LAPTOP' }
>> "%PS_MAP%" echo   elseif ($low -match 'phone^|iphone^|android^|pixel^|galaxy^|mobile^|ax-02^|private \(random\)^|apple^|samsung^|google') { $kind = 'PHONE' }
>> "%PS_MAP%" echo   elseif ($low -match 'halo^|rig^|server^|nas^|raspberry^|synology^|qnap^|supermicro^|nvidia^|mellanox^|vmware^|hyper-v^|qemu^|linux') { $kind = 'SERVER' }
>> "%PS_MAP%" echo   elseif ($low -match 'asus^|asrock^|gigabyte^|msi^|intel^|realtek') { $kind = 'PC' }
>> "%PS_MAP%" echo   elseif ($lbl -ne 'Unknown' -and $lbl -ne 'Private (Random)') { $kind = 'PC' }
>> "%PS_MAP%" echo   $nodes.Add([PSCustomObject]@{ ID = $id; IP = $ip; MAC = $mac; Label = $lbl; Rtt = $rtt; Vendor = $vnd; Tag = $tag; Kind = $kind })
>> "%PS_MAP%" echo }
>> "%PS_MAP%" echo $tl=[string][char]0x250C; $tr=[string][char]0x2510; $bl=[string][char]0x2514; $br=[string][char]0x2518
>> "%PS_MAP%" echo $hz=[string][char]0x2500; $vt=[string][char]0x2502; $td=[string][char]0x252C; $tu=[string][char]0x2534; $cr=[string][char]0x253C
>> "%PS_MAP%" echo $dt=[string][char]0x2022; $dg=[string][char]0x00B0; $eq=[string][char]0x2550; $md=[string][char]0x00B7
>> "%PS_MAP%" echo function Get-DeviceIcon([string]$kind) {
>> "%PS_MAP%" echo   switch ($kind) {
>> "%PS_MAP%" echo     'ROUTER' { return @(('   '+$vt+'  '+$vt+'   '),(' '+$tl+$hz+$tu+$hz+$hz+$tu+$hz+$tr+' '),(' '+$vt+' '+$dt+$dt+$dt+$dt+' '+$vt+' '),(' '+$bl+($hz*6)+$br+' ')) }
>> "%PS_MAP%" echo     'PC'     { return @(('  '+$tl+($hz*4)+$tr+'  '),('  '+$vt+' '+$dg+$dg+' '+$vt+'  '),('  '+$vt+'    '+$vt+'  '),('  '+$bl+($hz*4)+$br+'  ')) }
>> "%PS_MAP%" echo     'LAPTOP' { return @(('  '+$tl+($hz*4)+$tr+'  '),('  '+$vt+'    '+$vt+'  '),(' '+$tl+$tu+($hz*4)+$tu+$tr+' '),(' '+$bl+($hz*6)+$br+' ')) }
>> "%PS_MAP%" echo     'PHONE'  { return @(('  '+$tl+($hz*4)+$tr+'  '),('  '+$vt+' '+$hz+$hz+' '+$vt+'  '),('  '+$vt+'    '+$vt+'  '),('  '+$bl+$hz+'()'+$hz+$br+'  ')) }
>> "%PS_MAP%" echo     'SERVER' { return @((' '+$tl+($hz*6)+$tr+' '),(' '+$vt+' '+$eq+$eq+' '+$dt+' '+$vt+' '),(' '+$vt+' '+$eq+$eq+' '+$dt+' '+$vt+' '),(' '+$bl+($hz*6)+$br+' ')) }
>> "%PS_MAP%" echo     default  { return @(('   '+$tl+$hz+$hz+$tr+'   '),('   '+$vt+' ?'+$vt+'   '),('    '+$hz+$hz+'    '),('    '+$dt+'     ')) }
>> "%PS_MAP%" echo   }
>> "%PS_MAP%" echo }
>> "%PS_MAP%" echo function Get-KindColor([string]$kind) {
>> "%PS_MAP%" echo   switch ($kind) { 'ROUTER' { return $cCyn } 'SERVER' { return $cCyn } 'UNKNOWN' { return $cOrg } default { return $cGrn } }
>> "%PS_MAP%" echo }
>> "%PS_MAP%" echo function Center-Str([string]$s, [int]$w) {
>> "%PS_MAP%" echo   if ($s.Length -ge $w) { return $s.Substring(0, $w) }
>> "%PS_MAP%" echo   $padL = [math]::Floor(($w - $s.Length) / 2); $padR = $w - $s.Length - $padL
>> "%PS_MAP%" echo   return (' ' * $padL) + $s + (' ' * $padR)
>> "%PS_MAP%" echo }
>> "%PS_MAP%" echo $gwNode   = $nodes ^| Where-Object { $_.Tag -eq 'GW' } ^| Select-Object -First 1
>> "%PS_MAP%" echo $thisNode = $nodes ^| Where-Object { $_.Tag -eq 'THIS PC' } ^| Select-Object -First 1
>> "%PS_MAP%" echo $hub = if ($thisNode) { $thisNode } elseif ($gwNode) { $gwNode } else { $nodes ^| Select-Object -First 1 }
>> "%PS_MAP%" echo $peers = @($nodes ^| Where-Object { $_.IP -ne $hub.IP })
>> "%PS_MAP%" echo $cardW = 21; $perRow = 4
>> "%PS_MAP%" echo $cols = [math]::Min([math]::Max($peers.Count, 1), $perRow)
>> "%PS_MAP%" echo $totalW = [math]::Max($cols * $cardW, 42)
>> "%PS_MAP%" echo $hubCol = Get-KindColor $hub.Kind
>> "%PS_MAP%" echo $hubIcon = Get-DeviceIcon $hub.Kind
>> "%PS_MAP%" echo $hubTag = if ($hub.Tag) { '[' + $hub.ID + '] ' + $hub.Label + ' (' + $hub.Tag + ')' } else { '[' + $hub.ID + '] ' + $hub.Label }
>> "%PS_MAP%" echo foreach ($il in $hubIcon) { Write-Host ($hubCol + (Center-Str $il $totalW) + $cRst) }
>> "%PS_MAP%" echo Write-Host ($hubCol + (Center-Str $hubTag $totalW) + $cRst)
>> "%PS_MAP%" echo Write-Host ($cCyn + (Center-Str ($hub.IP + '  [' + $hub.Rtt + ']') $totalW) + $cRst)
>> "%PS_MAP%" echo if ($peers.Count -gt 0) {
>> "%PS_MAP%" echo   $mid = [math]::Floor($totalW / 2)
>> "%PS_MAP%" echo   Write-Host ($cYel + (' ' * $mid) + $vt + $cRst)
>> "%PS_MAP%" echo   for ($start = 0; $start -lt $peers.Count; $start += $perRow) {
>> "%PS_MAP%" echo     $end = [math]::Min($start + $perRow - 1, $peers.Count - 1)
>> "%PS_MAP%" echo     $slice = @($peers[$start..$end])
>> "%PS_MAP%" echo     $n = $slice.Count
>> "%PS_MAP%" echo     $rowW = $n * $cardW
>> "%PS_MAP%" echo     $offL = [math]::Floor(($totalW - $rowW) / 2)
>> "%PS_MAP%" echo     $centers = for ($k = 0; $k -lt $n; $k++) { $offL + ($k * $cardW) + [math]::Floor($cardW / 2) }
>> "%PS_MAP%" echo     if ($n -eq 1) {
>> "%PS_MAP%" echo       Write-Host ($cYel + (' ' * $centers[0]) + $vt + $cRst)
>> "%PS_MAP%" echo     } else {
>> "%PS_MAP%" echo       $busArr = (' ' * $totalW).ToCharArray()
>> "%PS_MAP%" echo       $cFirst = $centers[0]; $cLast = $centers[$n - 1]
>> "%PS_MAP%" echo       for ($x = $cFirst; $x -le $cLast; $x++) { $busArr[$x] = [char]0x2500 }
>> "%PS_MAP%" echo       foreach ($cx in $centers) { $busArr[$cx] = [char]0x252C }
>> "%PS_MAP%" echo       $busArr[$cFirst] = [char]0x250C; $busArr[$cLast] = [char]0x2510
>> "%PS_MAP%" echo       if ($mid -ge $cFirst -and $mid -le $cLast) {
>> "%PS_MAP%" echo         if ($busArr[$mid] -eq [char]0x252C) { $busArr[$mid] = [char]0x253C } else { $busArr[$mid] = [char]0x2534 }
>> "%PS_MAP%" echo       }
>> "%PS_MAP%" echo       Write-Host ($cYel + (-join $busArr) + $cRst)
>> "%PS_MAP%" echo       $dropArr = (' ' * $totalW).ToCharArray()
>> "%PS_MAP%" echo       foreach ($cx in $centers) { $dropArr[$cx] = [char]0x2502 }
>> "%PS_MAP%" echo       Write-Host ($cYel + (-join $dropArr) + $cRst)
>> "%PS_MAP%" echo     }
>> "%PS_MAP%" echo     for ($rLine = 0; $rLine -lt 4; $rLine++) {
>> "%PS_MAP%" echo       $out = (' ' * $offL)
>> "%PS_MAP%" echo       foreach ($nd in $slice) {
>> "%PS_MAP%" echo         $ic = Get-DeviceIcon $nd.Kind
>> "%PS_MAP%" echo         $col = Get-KindColor $nd.Kind
>> "%PS_MAP%" echo         $out += $col + (Center-Str $ic[$rLine] $cardW) + $cRst
>> "%PS_MAP%" echo       }
>> "%PS_MAP%" echo       Write-Host $out
>> "%PS_MAP%" echo     }
>> "%PS_MAP%" echo     $lblRow = (' ' * $offL); $ipRow = (' ' * $offL); $metaRow = (' ' * $offL)
>> "%PS_MAP%" echo     foreach ($nd in $slice) {
>> "%PS_MAP%" echo       $col = Get-KindColor $nd.Kind
>> "%PS_MAP%" echo       $nameStr = '[' + $nd.ID + '] ' + $nd.Label
>> "%PS_MAP%" echo       if ($nd.Tag -eq 'GW') { $gLbl = if ($nd.Label -and $nd.Label -ne 'GW' -and $nd.Label -ne 'Unknown') { $nd.Label } else { 'Router' }; $nameStr = '[' + $nd.ID + '] ' + $gLbl + ' [GW]' }
>> "%PS_MAP%" echo       $lblRow  += $col + (Center-Str $nameStr $cardW) + $cRst
>> "%PS_MAP%" echo       $ipRow   += $cPur + (Center-Str $nd.IP $cardW) + $cRst
>> "%PS_MAP%" echo       $rCol = if ($nd.Rtt -eq 'ARP') { $cYel } else { $cGrn }
>> "%PS_MAP%" echo       $metaRow += $rCol + (Center-Str ($nd.Rtt + ' ' + $md + ' ' + $nd.Kind) $cardW) + $cRst
>> "%PS_MAP%" echo     }
>> "%PS_MAP%" echo     Write-Host $lblRow
>> "%PS_MAP%" echo     Write-Host $ipRow
>> "%PS_MAP%" echo     Write-Host $metaRow
>> "%PS_MAP%" echo     if (($end + 1) -lt $peers.Count) {
>> "%PS_MAP%" echo       Write-Host ''
>> "%PS_MAP%" echo       Write-Host ($cYel + (' ' * $mid) + $vt + $cRst)
>> "%PS_MAP%" echo     }
>> "%PS_MAP%" echo   }
>> "%PS_MAP%" echo }
>> "%PS_MAP%" echo Write-Host ''
>> "%PS_MAP%" echo Write-Host ($cSub + 'Legend: ' + $cGrn + 'PC / Laptop / Phone   ' + $cCyn + 'Router / Server-AI   ' + $cOrg + '? Unknown' + $cGry + '   (Use [T] to tag any device icon ^& name)' + $cRst)
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_MAP%"
if exist "%PS_MAP%" del /f /q "%PS_MAP%" >nul 2>&1
set "NOVANET_SWEEP_CACHE="
set "NOVANET_FAV_FILE="

echo.
echo %C_SUBHDR%--- Visual Map Controls ---%C_RESET%
echo.
echo %C_SUBHDR%[T] %C_PURPLE%Tag / Set Device Name ^& Icon (e.g. AX-02 Phone, AX-03 Laptop, HALO Server)%C_RESET%
echo %C_SUBHDR%[R] %C_PURPLE%Re-sweep LAN ^& Refresh Map%C_RESET%
echo %C_PINK%[B] Back to Sweeper Actions%C_RESET%
echo.
<nul set /p "=%C_INPUT%Press [T/R/B]: "
choice /c TRB /n >nul
set "MAP_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%MAP_RC%"=="2" goto NET_DEVICES_RUN
if "%MAP_RC%"=="3" goto NET_DEV_ACTIONS

:NET_DEV_MAP_TAG
echo.
<nul set /p "=%C_INPUT%Enter device ID # to tag (or B to cancel): "
set "MT_ID="
set /p "MT_ID="
<nul set /p "=%C_RESET%"
if defined MT_ID set "MT_ID=!MT_ID:"=!"
if /I "!MT_ID!"=="B" goto NET_DEV_MAP
set "MT_IP="
set "MT_MAC="
for /f "usebackq tokens=1-3 delims=|" %%A in ("%SWEEP_CACHE%") do (
  if "%%~A"=="!MT_ID!" (
    set "MT_IP=%%~B"
    set "MT_MAC=%%~C"
  )
)
if "!MT_IP!"=="" (
  call :PRINT_ERR "Host ID not found."
  cscript //NoLogo "%SLEEP_VBS%" 900 >nul 2>&1
  goto NET_DEV_MAP
)
<nul set /p "=%C_INPUT%Enter name + type keyword for !MT_IP! (e.g. AX-02 Phone, AX-03 Laptop, HALO Rig): "
set "MT_LBL="
set /p "MT_LBL="
<nul set /p "=%C_RESET%"
if defined MT_LBL set "MT_LBL=!MT_LBL:"=!"
if /I "!MT_LBL!"=="B" goto NET_DEV_MAP
if "!MT_LBL!"=="" goto NET_DEV_MAP
call :FAV_UPSERT "!MT_IP!" "!MT_LBL!" "!MT_MAC!" "1"
goto NET_DEV_MAP

:NET_DEV_CUSTOM_SUBNET
echo.
<nul set /p "=%C_INPUT%Enter /24 subnet prefix (e.g. 192.168.1 or 10.0.0, Enter for auto, B to cancel): "
set "CS_IN="
set /p "CS_IN="
<nul set /p "=%C_RESET%"
if defined CS_IN set "CS_IN=!CS_IN:"=!"
if /I "!CS_IN!"=="B" goto NET_DEV_ACTIONS
set "SWEEP_CUSTOM_BASE=!CS_IN!"
goto NET_DEVICES_RUN

:NET_DEV_SAVE_FAV
echo.
if not exist "%SWEEP_CACHE%" (
  call :PRINT_ERR "No discovered hosts available to save."
  goto NET_DEV_ACTIONS
)
<nul set /p "=%C_INPUT%Enter discovered host ID # to save to Favorites (or B to cancel): "
set "SF_ID="
set /p "SF_ID="
<nul set /p "=%C_RESET%"
if defined SF_ID set "SF_ID=!SF_ID:"=!"
if /I "!SF_ID!"=="B" goto NET_DEV_ACTIONS
set "SF_IP="
set "SF_MAC="
set "SF_DEF_LBL="
for /f "usebackq tokens=1-4 delims=|" %%A in ("%SWEEP_CACHE%") do (
  if "%%~A"=="!SF_ID!" (
    set "SF_IP=%%~B"
    set "SF_MAC=%%~C"
    set "SF_DEF_LBL=%%~D"
  )
)
if "!SF_IP!"=="" (
  call :PRINT_ERR "Host ID not found in sweep results."
  goto NET_DEV_ACTIONS
)
<nul set /p "=%C_INPUT%Friendly label for !SF_IP! (Enter for '!SF_DEF_LBL!', or B to cancel): "
set "SF_LBL="
set /p "SF_LBL="
<nul set /p "=%C_RESET%"
if defined SF_LBL set "SF_LBL=!SF_LBL:"=!"
if /I "!SF_LBL!"=="B" goto NET_DEV_ACTIONS
if "!SF_LBL!"=="" set "SF_LBL=!SF_DEF_LBL!"
call :FAV_UPSERT "!SF_IP!" "!SF_LBL!" "!SF_MAC!" "1"
echo %C_GREEN%[:D] Saved !SF_IP! (!SF_LBL!, MAC: !SF_MAC!) to Pinned Favorites.%C_RESET%
goto NET_DEV_ACTIONS

:NET_DEV_WOL
echo.
echo %C_SUBHDR%--- Wake-on-LAN (WoL) Magic Packet Broadcaster ---%C_RESET%
echo.
set "WOL_BCAST=255.255.255.255"
if exist "%SWEEP_CACHE%" (
  for /f "usebackq tokens=1-5 delims=|" %%A in ("%SWEEP_CACHE%") do set "WOL_BCAST=%%~E"
)
set /a "WFAV_CNT=0"
if exist "%FAV_FILE%" (
  for /f "usebackq tokens=1-4 delims=|" %%A in ("%FAV_FILE%") do (
    if not "%%~C"=="-" if not "%%~C"=="" if not "%%~C"=="LOCAL-NIC" (
      set /a "WFAV_CNT+=1"
      set "WFAV_IP_!WFAV_CNT!=%%~A"
      set "WFAV_LB_!WFAV_CNT!=%%~B"
      set "WFAV_MC_!WFAV_CNT!=%%~C"
      echo   %C_SUBHDR%[F!WFAV_CNT!] %C_CYAN%%%~A %C_PURPLE%^(%%~B^) %C_YELLOW%MAC: %%~C%C_RESET%
    )
  )
  if !WFAV_CNT! GTR 0 echo.
)
<nul set /p "=%C_INPUT%Enter sweep ID #, Favorite (F1..F!WFAV_CNT!), or raw MAC (AA-BB-CC-DD-EE-FF, B=Cancel): "
set "WOL_IN="
set /p "WOL_IN="
<nul set /p "=%C_RESET%"
if defined WOL_IN set "WOL_IN=!WOL_IN:"=!"
if /I "!WOL_IN!"=="B" goto NET_DEV_ACTIONS
if "!WOL_IN!"=="" goto NET_DEV_ACTIONS

set "WOL_MAC=!WOL_IN!"
set "WOL_LABEL=!WOL_IN!"
:: Check sweep ID #
if exist "%SWEEP_CACHE%" (
  for /f "usebackq tokens=1-4 delims=|" %%A in ("%SWEEP_CACHE%") do (
    if "%%~A"=="!WOL_IN!" (
      set "WOL_MAC=%%~C"
      set "WOL_LABEL=%%~B (%%~D)"
    )
  )
)
:: Check Favorite F#
if /I "!WOL_IN:~0,1!"=="F" (
  set "W_IDX=!WOL_IN:~1!"
  for /L %%K in (1,1,!WFAV_CNT!) do (
    if "!W_IDX!"=="%%K" (
      set "WOL_MAC=!WFAV_MC_%%K!"
      set "WOL_LABEL=!WFAV_IP_%%K! (!WFAV_LB_%%K!)"
    )
  )
)

set "NOVANET_WOL_MAC=!WOL_MAC!"
set "NOVANET_WOL_BCAST=!WOL_BCAST!"
set "NOVANET_WOL_LABEL=!WOL_LABEL!"
set "PS_WOL=%TEMP%\novanet_wol_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_WOL%" echo $cGrn = '%C_GREEN%'; $cCyn = '%C_CYAN%'; $cPur = '%C_PURPLE%'; $cRed = '%C_RED_BRIGHT%'; $cRst = '%C_RESET%'
>> "%PS_WOL%" echo $rawMac = "$env:NOVANET_WOL_MAC".Trim()
>> "%PS_WOL%" echo $bcast  = "$env:NOVANET_WOL_BCAST".Trim()
>> "%PS_WOL%" echo $label  = "$env:NOVANET_WOL_LABEL".Trim()
>> "%PS_WOL%" echo $clean = ($rawMac -replace '[^^0-9A-Fa-f]', '').ToUpper()
>> "%PS_WOL%" echo if ($clean.Length -ne 12) { Write-Host ($cRed + '[!] Invalid MAC address: ' + $rawMac + ' (expected 12 hex digits, e.g. AA-BB-CC-DD-EE-FF).' + $cRst); exit 1 }
>> "%PS_WOL%" echo $macBytes = for ($i = 0; $i -lt 12; $i += 2) { [Convert]::ToByte($clean.Substring($i, 2), 16) }
>> "%PS_WOL%" echo [byte[]]$pkt = @(0xFF) * 6 + ($macBytes * 16)
>> "%PS_WOL%" echo $udp = New-Object System.Net.Sockets.UdpClient
>> "%PS_WOL%" echo try {
>> "%PS_WOL%" echo   $udp.EnableBroadcast = $true
>> "%PS_WOL%" echo   $targets = @('255.255.255.255')
>> "%PS_WOL%" echo   if ($bcast -and $bcast -ne '255.255.255.255') { $targets += $bcast }
>> "%PS_WOL%" echo   foreach ($t in ($targets ^| Select-Object -Unique)) {
>> "%PS_WOL%" echo     [void]$udp.Send($pkt, $pkt.Length, $t, 9)
>> "%PS_WOL%" echo     [void]$udp.Send($pkt, $pkt.Length, $t, 7)
>> "%PS_WOL%" echo   }
>> "%PS_WOL%" echo   $fmtMac = ($clean -replace '(.{2})(?!$)', '$1-')
>> "%PS_WOL%" echo   Write-Host ($cGrn + '[:D] Sent 102-byte Wake-on-LAN Magic Packet to ' + $cCyn + $fmtMac + $cPur + ' (' + $label + ') via ' + ($targets -join ', ') + ' [UDP 9/7]' + $cRst)
>> "%PS_WOL%" echo } catch {
>> "%PS_WOL%" echo   Write-Host ($cRed + '[!] WoL broadcast failed: ' + $_.Exception.Message + $cRst)
>> "%PS_WOL%" echo } finally { $udp.Close() }
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_WOL%"
if exist "%PS_WOL%" del /f /q "%PS_WOL%" >nul 2>&1
set "NOVANET_WOL_MAC="
set "NOVANET_WOL_BCAST="
set "NOVANET_WOL_LABEL="
goto NET_DEV_ACTIONS

:: ============================================================================
:: [4] NETWORK TROUBLESHOOTER
:: ============================================================================
:NET_TROUBLESHOOT
cls
echo %C_HEADER%=== [4] NETWORK TROUBLESHOOTING ^& DIAGNOSTIC ===%C_RESET%
echo.
call :DOT_ANIM "Inspecting adapters, IP leases, gateways, and DNS" 2
set "PS_M5=%TEMP%\novanet_m5_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_M5%" echo $cSub = '%C_SUBHDR%'; $cBody = '%C_PURPLE%'; $cCrit = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cOk = '%C_GREEN%'; $cNonCrit = '%C_ORANGE%'; $cRst = '%C_RESET%'
>> "%PS_M5%" echo $critical = New-Object System.Collections.Generic.List[string]
>> "%PS_M5%" echo $nonCrit = New-Object System.Collections.Generic.List[string]
>> "%PS_M5%" echo $hasAnyConnection = $false
>> "%PS_M5%" echo $adapters = @(Get-NetAdapter -ErrorAction SilentlyContinue ^| Where-Object { $_.InterfaceDescription -notlike '*Loopback*' })
>> "%PS_M5%" echo $allIps = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue)
>> "%PS_M5%" echo $allGws = @(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Sort-Object RouteMetric)
>> "%PS_M5%" echo $allDns = @(Get-DnsClientServerAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue)
>> "%PS_M5%" echo Write-Host ($cSub + '--- Adapter ^& IPv4 Audit ---' + $cRst); Write-Host ''
>> "%PS_M5%" echo if ($adapters.Count -eq 0) {
>> "%PS_M5%" echo   Write-Host ($cNonCrit + '[?] No network adapters detected on this system' + $cRst); Write-Host ''
>> "%PS_M5%" echo   $nonCrit.Add('No non-loopback network adapters were detected')
>> "%PS_M5%" echo } else {
>> "%PS_M5%" echo   foreach ($a in $adapters) {
>> "%PS_M5%" echo     $ifIdx = $a.ifIndex
>> "%PS_M5%" echo     $ips = @($allIps ^| Where-Object { $_.InterfaceIndex -eq $ifIdx })
>> "%PS_M5%" echo     $gw = ($allGws ^| Where-Object { $_.InterfaceIndex -eq $ifIdx } ^| Select-Object -First 1).NextHop
>> "%PS_M5%" echo     $dnsObj = $allDns ^| Where-Object { $_.InterfaceIndex -eq $ifIdx } ^| Select-Object -First 1
>> "%PS_M5%" echo     $dns = if ($dnsObj -and $dnsObj.ServerAddresses) { $dnsObj.ServerAddresses -join ', ' } else { 'None' }
>> "%PS_M5%" echo     if (-not $gw) { $gw = 'None' }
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
>> "%PS_M5%" echo $primaryGw = ($allGws ^| Select-Object -First 1).NextHop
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
>> "%PS_M5%" echo   if ($critical.Count -gt 0) { foreach ($c in $critical) { Write-Host ($cCrit + '[!] CRITICAL: ' + $c + $cRst) } }
>> "%PS_M5%" echo   if ($nonCrit.Count -gt 0) { foreach ($n in $nonCrit) { Write-Host ($cNonCrit + '[?] NON-CRITICAL: ' + $n + $cRst) } }
>> "%PS_M5%" echo   if ($critical.Count -gt 0 -or $nonCrit.Count -gt 0) {
>> "%PS_M5%" echo     Write-Host ($cOk + '[:D] All other Network Adapters and Systems are fully functional' + $cRst)
>> "%PS_M5%" echo   } else {
>> "%PS_M5%" echo     Write-Host ($cOk + '[:D] All Network Adapters and Systems are fully functional' + $cRst)
>> "%PS_M5%" echo   }
>> "%PS_M5%" echo }
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_M5%"
if exist "%PS_M5%" del /f /q "%PS_M5%" >nul 2>&1

echo.
echo %C_SUBHDR%--- Quick Repair Actions ---%C_RESET%
echo.
echo %C_SUBHDR%[F] %C_PURPLE%Flush DNS Resolver Cache (ipconfig /flushdns)%C_RESET%
echo %C_SUBHDR%[R] %C_PURPLE%Release ^& Renew DHCP IP Lease (auto-saves restore point first)%C_RESET%
echo %C_SUBHDR%[A] %C_PURPLE%Full Network Refresh (auto-saves restore point first)%C_RESET%
echo %C_SUBHDR%[S] %C_PURPLE%Re-run Troubleshooter Scan%C_RESET%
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
  call :PRINT_ERR "NovaNET failed to execute the command (Try running NovaNET with Administrator Privileges?)"
  echo.
  echo %C_PINK%Press any key to re-scan...%C_RESET%
  pause >nul
  goto NET_TROUBLESHOOT
)
call :DOT_ANIM_FINISH
echo %C_GREEN%[:D] DNS cache cleared%C_RESET%
echo.
echo %C_PINK%Press any key to re-scan...%C_RESET%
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
  call :PRINT_ERR "NovaNET failed to execute the command (Try running NovaNET with Administrator Privileges?)"
  echo.
  echo %C_PINK%Press any key to re-scan...%C_RESET%
  pause >nul
  goto NET_TROUBLESHOOT
)
call :DOT_ANIM_FINISH
echo %C_GREEN%[:D] DHCP renewal complete%C_RESET%
echo.
echo %C_PINK%Press any key to re-scan...%C_RESET%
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
  call :PRINT_ERR "NovaNET failed to execute the command (Try running NovaNET with Administrator Privileges?)"
  echo.
  echo %C_PINK%Press any key to re-scan...%C_RESET%
  pause >nul
  goto NET_TROUBLESHOOT
)
call :DOT_ANIM_FINISH
echo %C_GREEN%[:D] Full network refresh completed%C_RESET%
echo.
echo %C_PINK%Press any key to re-scan...%C_RESET%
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
setlocal DisableDelayedExpansion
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
>> "%PS_SEL%" echo     Write-Host ($cSub + '[' + ($i + 1) + '] ' + $cCyn + $adapters[$i].Name + $cPur + ' (' + $adapters[$i].InterfaceDescription + ')' + $tag + $cRst)
>> "%PS_SEL%" echo   }
>> "%PS_SEL%" echo   exit 2
>> "%PS_SEL%" echo }
endlocal

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SEL%"
set "SEL_MODE=%ERRORLEVEL%"
if exist "%PS_SEL%" del /f /q "%PS_SEL%" >nul 2>&1

set "AD_CHOICE="
if "%SEL_MODE%"=="1" set "AD_CHOICE=1"
if "%SEL_MODE%"=="2" (
  echo.
  <nul set /p "=%C_INPUT%Select adapter number (or Enter for default): "
  set /p "AD_CHOICE="
  <nul set /p "=%C_RESET%"
)

set "NOVANET_AD_CHOICE=!AD_CHOICE!"
echo.
set "PS_ST=%TEMP%\novanet_st_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_ST%" echo $esc = '%ESC%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cSub = '%C_SUBHDR%'; $cInp = '%C_INPUT%'; $cRed = '%C_RED_BRIGHT%'; $cOrg = '%C_ORANGE%'; $cGrn = '%C_GREEN%'; $cRst = '%C_RESET%'
>> "%PS_ST%" echo $choiceRaw = "$env:NOVANET_AD_CHOICE".Trim()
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
>> "%PS_ST%" echo $pingMs = 'N/A'; $dlMbps = 'N/A'; $ulMbps = 'N/A'
>> "%PS_ST%" echo try {
>> "%PS_ST%" echo   $p = New-Object System.Net.NetworkInformation.Ping
>> "%PS_ST%" echo   try {
>> "%PS_ST%" echo     $times = @()
>> "%PS_ST%" echo     1..4 ^| ForEach-Object { Update-Pct ($_ * 5); $res = $p.Send('8.8.8.8', 1500); if ($res.Status -eq 'Success') { $times += $res.RoundtripTime } }
>> "%PS_ST%" echo     if ($times.Count -gt 0) { $pingMs = ([math]::Round((($times ^| Measure-Object -Average).Average), 1)).ToString() + ' ms' }
>> "%PS_ST%" echo   } catch {} finally { $p.Dispose() }
>> "%PS_ST%" echo   Update-Pct 20
>> "%PS_ST%" echo   $wc = New-Object System.Net.WebClient; $wc.Headers.Add('User-Agent', 'NovaNET/2.3')
>> "%PS_ST%" echo   try {
>> "%PS_ST%" echo     $sw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_ST%" echo     $t = $wc.DownloadDataTaskAsync('https://speed.cloudflare.com/__down?bytes=25000000')
>> "%PS_ST%" echo     $dlPct = 20
>> "%PS_ST%" echo     while (-not $t.Wait(150)) { if ($sw.Elapsed.TotalSeconds -gt 20) { $wc.CancelAsync(); break }; if ($dlPct -lt 59) { $dlPct++ }; Update-Pct $dlPct }
>> "%PS_ST%" echo     $sw.Stop(); if ($t.Status -eq 'RanToCompletion' -and $t.Result.Length -gt 0) { $mbps = (($t.Result.Length * 8) / 1e6) / [math]::Max($sw.Elapsed.TotalSeconds, 0.01); $dlMbps = ([math]::Round($mbps, 2)).ToString() + ' Mbps' }
>> "%PS_ST%" echo   } catch {} finally { $wc.Dispose() }
>> "%PS_ST%" echo   Update-Pct 60
>> "%PS_ST%" echo   $wc2 = New-Object System.Net.WebClient; $wc2.Headers.Add('User-Agent', 'NovaNET/2.3')
>> "%PS_ST%" echo   try {
>> "%PS_ST%" echo     $payload = New-Object byte[] 10000000; $sw2 = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_ST%" echo     $t2 = $wc2.UploadDataTaskAsync('https://speed.cloudflare.com/__up', 'POST', $payload)
>> "%PS_ST%" echo     $ulPct = 60
>> "%PS_ST%" echo     while (-not $t2.Wait(150)) { if ($sw2.Elapsed.TotalSeconds -gt 20) { $wc2.CancelAsync(); break }; if ($ulPct -lt 99) { $ulPct++ }; Update-Pct $ulPct }
>> "%PS_ST%" echo     $sw2.Stop(); if ($t2.Status -eq 'RanToCompletion') { $mbps2 = (($payload.Length * 8) / 1e6) / [math]::Max($sw2.Elapsed.TotalSeconds, 0.01); $ulMbps = ([math]::Round($mbps2, 2)).ToString() + ' Mbps' }
>> "%PS_ST%" echo   } catch {} finally { $wc2.Dispose() }
>> "%PS_ST%" echo } finally {
>> "%PS_ST%" echo   if ($targetNic) {
>> "%PS_ST%" echo     foreach ($rIp in $addedRoutes) {
>> "%PS_ST%" echo       Remove-NetRoute -DestinationPrefix ($rIp + '/32') -InterfaceIndex $targetNic.ifIndex -Confirm:$false -ErrorAction SilentlyContinue
>> "%PS_ST%" echo     }
>> "%PS_ST%" echo   }
>> "%PS_ST%" echo }
>> "%PS_ST%" echo Update-Pct 100
>> "%PS_ST%" echo Write-Host ''; Write-Host ''
>> "%PS_ST%" echo Write-Host ($cSub + '--- Speed Test Results (Target: 8.8.8.8 / Cloudflare Endpoint) ---' + $cRst)
>> "%PS_ST%" echo Write-Host ''
>> "%PS_ST%" echo $pCol = if ($pingMs -eq 'N/A') { $cRed } else { $cGrn }
>> "%PS_ST%" echo $dCol = if ($dlMbps -eq 'N/A') { $cRed } else { $cGrn }
>> "%PS_ST%" echo $uCol = if ($ulMbps -eq 'N/A') { $cRed } else { $cGrn }
>> "%PS_ST%" echo Write-Host ($cSub + 'Ping     : ' + $pCol + $pingMs + $cRst)
>> "%PS_ST%" echo Write-Host ($cSub + 'Download : ' + $dCol + $dlMbps + $cRst)
>> "%PS_ST%" echo Write-Host ($cSub + 'Upload   : ' + $uCol + $ulMbps + $cRst)
endlocal

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_ST%"
if exist "%PS_ST%" del /f /q "%PS_ST%" >nul 2>&1
set "NOVANET_AD_CHOICE="

:ST_POST_MENU
echo.
echo %C_SUBHDR%--- Next Actions ---%C_RESET%
echo.
echo %C_SUBHDR%[T] %C_PURPLE%Test another / re-run adapter speed test%C_RESET%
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
:: [6] LIVE LATENCY & THROUGHPUT MONITOR (PERCENTAGE PROGRESS + CUSTOM THRESHOLDS)
:: ============================================================================
:LIVE_MONITOR
cls
echo %C_HEADER%=== [6] LIVE LATENCY ^& THROUGHPUT MONITOR ===%C_RESET%
echo.
:LM_TARGET_PROMPT
call :PROMPT_TARGET "Target IP/Host" "1.1.1.1" LM_TARGET
if errorlevel 1 goto MENU

:LM_PORT_PROMPT
<nul set /p "=%C_INPUT%Enter TCP Port to probe (default ICMP Ping, 1-65535, or B to cancel): "
set "LM_PORT="
set /p "LM_PORT="
<nul set /p "=%C_RESET%"
if defined LM_PORT set "LM_PORT=!LM_PORT:"=!"
if /I "!LM_PORT!"=="B" goto MENU
if "!LM_PORT!"=="" set "LM_PORT=ICMP"
if /I not "!LM_PORT!"=="ICMP" (
  call :VALIDATE_PORT "!LM_PORT!" LM_PORT
  if errorlevel 1 (
    call :PRINT_ERR "Invalid port. Enter 1-65535 or press Enter for ICMP Ping."
    goto LM_PORT_PROMPT
  )
)

set "NOVANET_LM_TARGET=!LM_TARGET!"
set "NOVANET_LM_PORT=!LM_PORT!"
echo.
echo.
call :DOT_ANIM "Initializing live latency & throughput graph for !LM_TARGET! (!LM_PORT!)" 1 "no_done"

set "PS_LM=%TEMP%\novanet_lm_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_LM%" echo $esc = '%ESC%'; $cHdr = '%C_HEADER%'; $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cGry = '%C_DARK_GREY%'; $cPink = '%C_PINK%'; $cRst = '%C_RESET%'
>> "%PS_LM%" echo function Read-ConsoleNavKey {
>> "%PS_LM%" echo   $lastKey = $null
>> "%PS_LM%" echo   while ([Console]::KeyAvailable) { $lastKey = [Console]::ReadKey($true) }
>> "%PS_LM%" echo   if ($null -eq $lastKey) { return '' }
>> "%PS_LM%" echo   if ($lastKey.Key -eq [ConsoleKey]::Escape) { return 'ESC' }
>> "%PS_LM%" echo   return $lastKey.KeyChar.ToString().ToUpper()
>> "%PS_LM%" echo }
>> "%PS_LM%" echo function Get-DelayColor { param([double]$ms)
>> "%PS_LM%" echo   if ($ms -lt 0 -or $ms -ge 100) { return $cRed }
>> "%PS_LM%" echo   if ($ms -ge 75) { return $cOrg }
>> "%PS_LM%" echo   if ($ms -ge 50) { return $cYel }
>> "%PS_LM%" echo   return $cGrn
>> "%PS_LM%" echo }
>> "%PS_LM%" echo $target = "$env:NOVANET_LM_TARGET".Trim()
>> "%PS_LM%" echo $portRaw = "$env:NOVANET_LM_PORT".Trim()
>> "%PS_LM%" echo $useTcp = ($portRaw -ine 'ICMP')
>> "%PS_LM%" echo $tcpPort = if ($useTcp) { [int]$portRaw } else { 0 }
>> "%PS_LM%" echo $modeLabel = if ($useTcp) { $target + ':' + $tcpPort + ' (TCP)' } else { $target + ' (ICMP)' }
>> "%PS_LM%" echo [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Initializing live latency ^& throughput graph for ' + $target + ' (' + $portRaw + ') ' + $cOrg + '[95%%]' + $cRst)
>> "%PS_LM%" echo $nicObj = [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() ^| Where-Object { $_.OperationalStatus -eq 'Up' -and $_.NetworkInterfaceType -ne 'Loopback' -and $_.GetIPProperties().GatewayAddresses.Count -gt 0 } ^| Select-Object -First 1
>> "%PS_LM%" echo if (-not $nicObj) { $nicObj = [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() ^| Where-Object { $_.OperationalStatus -eq 'Up' -and $_.NetworkInterfaceType -ne 'Loopback' } ^| Select-Object -First 1 }
>> "%PS_LM%" echo $nicName = if ($nicObj) { $nicObj.Name } else { 'Default' }
>> "%PS_LM%" echo $width = 24; $rows = 6
>> "%PS_LM%" echo $latHist = New-Object System.Collections.Generic.List[double]
>> "%PS_LM%" echo $spdHist = New-Object System.Collections.Generic.List[double]
>> "%PS_LM%" echo $sent = 0; $lost = 0; $peakMbps = 0.0
>> "%PS_LM%" echo $prevBytes = 0.0; $prevSw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_LM%" echo if ($nicObj) { $st0 = $nicObj.GetIPv4Statistics(); $prevBytes = [double]($st0.BytesReceived + $st0.BytesSent) }
>> "%PS_LM%" echo $pinger = New-Object System.Net.NetworkInformation.Ping
>> "%PS_LM%" echo $block = [string][char]0x2588; $shade = [string][char]0x2591
>> "%PS_LM%" echo [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Initializing live latency ^& throughput graph for ' + $target + ' (' + $portRaw + ') ' + $cGrn + '[100%%]' + $cRst)
>> "%PS_LM%" echo Start-Sleep -Milliseconds 120
>> "%PS_LM%" echo [Console]::Clear()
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
>> "%PS_LM%" echo         if ($iar.AsyncWaitHandle.WaitOne(850, $false) -and $tcp.Connected) { $tcp.EndConnect($iar); $sw.Stop(); $curMs = [math]::Round($sw.Elapsed.TotalMilliseconds, 1) } else { $lost++ }
>> "%PS_LM%" echo       } catch { $lost++ } finally { $tcp.Close() }
>> "%PS_LM%" echo     } else {
>> "%PS_LM%" echo       try {
>> "%PS_LM%" echo         $res = $pinger.Send($target, 850)
>> "%PS_LM%" echo         if ($res.Status -eq 'Success') { $curMs = [math]::Round([double]$res.RoundtripTime, 1) } else { $lost++ }
>> "%PS_LM%" echo       } catch { $lost++ }
>> "%PS_LM%" echo     }
>> "%PS_LM%" echo     $curMbps = 0.0
>> "%PS_LM%" echo     if ($nicObj) {
>> "%PS_LM%" echo       $st1 = $nicObj.GetIPv4Statistics()
>> "%PS_LM%" echo       $elSec = [math]::Max($prevSw.Elapsed.TotalSeconds, 0.05)
>> "%PS_LM%" echo       $nowBytes = [double]($st1.BytesReceived + $st1.BytesSent)
>> "%PS_LM%" echo       $deltaB = [math]::Max($nowBytes - $prevBytes, 0)
>> "%PS_LM%" echo       $curMbps = [math]::Round((($deltaB * 8) / 1e6) / $elSec, 2)
>> "%PS_LM%" echo       $prevBytes = $nowBytes; $prevSw.Restart()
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
>> "%PS_LM%" echo     [void]$sb.AppendLine($cSub + 'Target: ' + $cCyn + $modeLabel + $cSub + '  ^|  NIC: ' + $cPur + $nicName + $cSub + '  ^|  Samples: ' + $cYel + $sent + $cRst + '          ')
>> "%PS_LM%" echo     [void]$sb.AppendLine('')
>> "%PS_LM%" echo     $lastCol = Get-DelayColor $curMs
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
>> "%PS_LM%" echo               $bCol = Get-DelayColor $v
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
>> "%PS_LM%" echo     [void]$sb.AppendLine($cSub + '[R] ' + $cPur + 'Reset Graph History    ' + $cPink + '[Q / B] Stop ^& Return to Main Menu' + $cRst + '          ')
>> "%PS_LM%" echo     [Console]::Write($sb.ToString())
>> "%PS_LM%" echo     $exitLoop = $false
>> "%PS_LM%" echo     while ($true) {
>> "%PS_LM%" echo       $k = Read-ConsoleNavKey
>> "%PS_LM%" echo       if ($k -in @('Q','B','ESC')) { $exitLoop = $true; break }
>> "%PS_LM%" echo       if ($k -eq 'R') { $latHist.Clear(); $spdHist.Clear(); $sent = 0; $lost = 0; $peakMbps = 0.0; break }
>> "%PS_LM%" echo       if ($tickSw.ElapsedMilliseconds -ge 1000) { break }
>> "%PS_LM%" echo       Start-Sleep -Milliseconds 35
>> "%PS_LM%" echo     }
>> "%PS_LM%" echo     if ($exitLoop) { break }
>> "%PS_LM%" echo   }
>> "%PS_LM%" echo } finally { [Console]::CursorVisible = $true; if ($pinger) { $pinger.Dispose() } }
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_LM%"
if exist "%PS_LM%" del /f /q "%PS_LM%" >nul 2>&1
set "NOVANET_LM_TARGET="
set "NOVANET_LM_PORT="
goto MENU

:: ============================================================================
:: [7] LOCAL AI API LATENCY, TTFT & TOK/S PROBE (LLM + FLUX / COMFYUI)
:: ============================================================================
:AI_LATENCY
cls
echo %C_HEADER%=== [7] LOCAL AI API LATENCY, TTFT ^& TOK/S PROBE ===%C_RESET%
echo.
:AI_HOST_PROMPT
call :PROMPT_TARGET "Local AI Host" "127.0.0.1" AI_HOST
if errorlevel 1 goto MENU

:AI_PORT_PROMPT
<nul set /p "=%C_INPUT%Enter API Port (default AUTO-SCAN LLM + Flux/ComfyUI ports, or B to cancel): "
set "AI_PORT="
set /p "AI_PORT="
<nul set /p "=%C_RESET%"
if defined AI_PORT set "AI_PORT=!AI_PORT:"=!"
if /I "!AI_PORT!"=="B" goto MENU
if "!AI_PORT!"=="" set "AI_PORT=AUTO"
if /I not "!AI_PORT!"=="AUTO" (
  call :VALIDATE_PORT "!AI_PORT!" AI_PORT
  if errorlevel 1 (
    call :PRINT_ERR "Invalid port. Enter 1-65535 or press Enter for AUTO-SCAN."
    goto AI_PORT_PROMPT
  )
)

set "NOVANET_AI_HOST=!AI_HOST!"
set "NOVANET_AI_PORT=!AI_PORT!"
echo.
echo.
goto AI_PROBE_EXEC

:AI_RERUN_DIRECT
set "NOVANET_AI_HOST=!AI_HOST!"
set "NOVANET_AI_PORT=!AI_PORT!"
cls
echo %C_HEADER%=== [7] LOCAL AI API LATENCY, TTFT ^& TOK/S PROBE ===%C_RESET%
echo.

:AI_PROBE_EXEC
set "PS_AI=%TEMP%\novanet_ai_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_AI%" echo $esc = '%ESC%'; $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cRst = '%C_RESET%'
>> "%PS_AI%" echo $target = "$env:NOVANET_AI_HOST".Trim()
>> "%PS_AI%" echo $portIn = "$env:NOVANET_AI_PORT".Trim()
>> "%PS_AI%" echo function Update-AiPct { param([int]$pct) $pCol = if ($pct -ge 91) { $cGrn } elseif ($pct -ge 34) { $cOrg } else { $cRed }; [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Probing Local AI (LLM + Flux) endpoints on ' + $cCyn + $target + ' ' + $pCol + '[' + $pct + '%%]' + $cRst) }
>> "%PS_AI%" echo Update-AiPct 5
>> "%PS_AI%" echo $knownPorts = @(
>> "%PS_AI%" echo   @{ Port = 11434; Engine = 'Ollama (LLM)'; Kind = 'LLM' },
>> "%PS_AI%" echo   @{ Port = 1234;  Engine = 'LM Studio (LLM)'; Kind = 'LLM' },
>> "%PS_AI%" echo   @{ Port = 9931;  Engine = 'llama-server (default)'; Kind = 'LLM' },
>> "%PS_AI%" echo   @{ Port = 8080;  Engine = 'llama.cpp / LocalAI'; Kind = 'LLM' },
>> "%PS_AI%" echo   @{ Port = 8000;  Engine = 'vLLM / Custom HALO API'; Kind = 'LLM' },
>> "%PS_AI%" echo   @{ Port = 5000;  Engine = 'HALO / Flask / FastAPI'; Kind = 'LLM' },
>> "%PS_AI%" echo   @{ Port = 3000;  Engine = 'Open WebUI / Frontend'; Kind = 'WEB' },
>> "%PS_AI%" echo   @{ Port = 8188;  Engine = 'ComfyUI (Flux / Diffusion)'; Kind = 'COMFY' },
>> "%PS_AI%" echo   @{ Port = 7860;  Engine = 'Forge / A1111 (Flux / SD)'; Kind = 'SDWEB' }
>> "%PS_AI%" echo )
>> "%PS_AI%" echo $scanList = if ($portIn -ieq 'AUTO') { $knownPorts } else { @(@{ Port = [int]$portIn; Engine = 'Custom AI Endpoint'; Kind = 'AUTO' }) }
>> "%PS_AI%" echo $activeEndpoints = New-Object System.Collections.Generic.List[object]
>> "%PS_AI%" echo $probeSw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AI%" echo $probes = foreach ($item in $scanList) {
>> "%PS_AI%" echo   $tcp = New-Object System.Net.Sockets.TcpClient
>> "%PS_AI%" echo   $sw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AI%" echo   $iar = $null; try { $iar = $tcp.BeginConnect($target, $item.Port, $null, $null) } catch {}
>> "%PS_AI%" echo   [PSCustomObject]@{ Item = $item; Client = $tcp; Handle = $iar; Timer = $sw }
>> "%PS_AI%" echo }
>> "%PS_AI%" echo Update-AiPct 25
>> "%PS_AI%" echo while ($probeSw.ElapsedMilliseconds -lt 350) {
>> "%PS_AI%" echo   $pending = $false
>> "%PS_AI%" echo   foreach ($pr in $probes) { if ($pr.Handle -and -not $pr.Handle.IsCompleted) { $pending = $true; break } }
>> "%PS_AI%" echo   if (-not $pending) { break }
>> "%PS_AI%" echo   Start-Sleep -Milliseconds 15
>> "%PS_AI%" echo }
>> "%PS_AI%" echo foreach ($pr in $probes) {
>> "%PS_AI%" echo   try {
>> "%PS_AI%" echo     if ($pr.Handle -and $pr.Handle.IsCompleted -and $pr.Client.Connected) {
>> "%PS_AI%" echo       $pr.Client.EndConnect($pr.Handle); $pr.Timer.Stop()
>> "%PS_AI%" echo       $activeEndpoints.Add([PSCustomObject]@{ Port = $pr.Item.Port; Engine = $pr.Item.Engine; Kind = $pr.Item.Kind; TcpMs = [math]::Round($pr.Timer.Elapsed.TotalMilliseconds, 2) })
>> "%PS_AI%" echo     }
>> "%PS_AI%" echo   } catch {} finally { $pr.Client.Close() }
>> "%PS_AI%" echo }
>> "%PS_AI%" echo Update-AiPct 50
>> "%PS_AI%" echo $bindWarn = $false
>> "%PS_AI%" echo if ($target -eq '127.0.0.1' -or $target -ieq 'localhost') {
>> "%PS_AI%" echo   $localListen = @(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue ^| Where-Object { $_.LocalPort -in @(11434,1234,9931,8080,8000,5000,3000,8188,7860) -and ($_.LocalAddress -eq '127.0.0.1' -or $_.LocalAddress -eq '::1') })
>> "%PS_AI%" echo   if ($localListen.Count -gt 0) { $bindWarn = $true }
>> "%PS_AI%" echo }
>> "%PS_AI%" echo $probeResults = New-Object System.Collections.Generic.List[object]
>> "%PS_AI%" echo $epIdx = 0; $epTotal = [math]::Max($activeEndpoints.Count, 1)
>> "%PS_AI%" echo foreach ($ep in $activeEndpoints) {
>> "%PS_AI%" echo   $epIdx++; Update-AiPct ([math]::Min(55 + [math]::Round(($epIdx / $epTotal) * 40), 95))
>> "%PS_AI%" echo   $baseUrl = 'http://' + $target + ':' + $ep.Port
>> "%PS_AI%" echo   $models = @(); $apiMs = 'N/A'; $ttftMs = 'N/A'; $tokSec = 'N/A'; $extraInfo = ''
>> "%PS_AI%" echo   $detectedKind = $ep.Kind
>> "%PS_AI%" echo   $comfyHandled = $false
>> "%PS_AI%" echo   if ($detectedKind -eq 'COMFY' -or $detectedKind -eq 'AUTO') {
>> "%PS_AI%" echo     try {
>> "%PS_AI%" echo       $swC = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AI%" echo       $sysStats = Invoke-RestMethod -Uri ($baseUrl + '/system_stats') -Method Get -TimeoutSec 3 -ErrorAction Stop
>> "%PS_AI%" echo       $swC.Stop(); $apiMs = ([math]::Round($swC.Elapsed.TotalMilliseconds, 1)).ToString() + ' ms'
>> "%PS_AI%" echo       $comfyHandled = $true
>> "%PS_AI%" echo       if ($ep.Engine -eq 'Custom AI Endpoint') { $ep.Engine = 'ComfyUI (Flux / Diffusion)' }
>> "%PS_AI%" echo       $qInfo = Invoke-RestMethod -Uri ($baseUrl + '/queue') -Method Get -TimeoutSec 2 -ErrorAction SilentlyContinue
>> "%PS_AI%" echo       $runCnt = if ($qInfo -and $qInfo.queue_running) { @($qInfo.queue_running).Count } else { 0 }
>> "%PS_AI%" echo       $pendCnt = if ($qInfo -and $qInfo.queue_pending) { @($qInfo.queue_pending).Count } else { 0 }
>> "%PS_AI%" echo       $devStr = ''
>> "%PS_AI%" echo       if ($sysStats.devices -and @($sysStats.devices).Count -gt 0) {
>> "%PS_AI%" echo         $d0 = $sysStats.devices[0]
>> "%PS_AI%" echo         $vFree = [math]::Round($d0.vram_free / 1GB, 2); $vTot = [math]::Round($d0.vram_total / 1GB, 2)
>> "%PS_AI%" echo         $vUsed = [math]::Round($vTot - $vFree, 2)
>> "%PS_AI%" echo         $devStr = $d0.name + ' (' + $vUsed + ' / ' + $vTot + ' GB VRAM used)'
>> "%PS_AI%" echo       }
>> "%PS_AI%" echo       $ttftMs = 'Queue: ' + $runCnt + ' running / ' + $pendCnt + ' pending'
>> "%PS_AI%" echo       $tokSec = if ($runCnt -gt 0) { 'BUSY (Generating)' } else { 'IDLE (Ready)' }
>> "%PS_AI%" echo       $extraInfo = if ($devStr) { $devStr } else { 'ComfyUI Backend Active' }
>> "%PS_AI%" echo     } catch {}
>> "%PS_AI%" echo   }
>> "%PS_AI%" echo   if (-not $comfyHandled -and ($detectedKind -eq 'SDWEB' -or $detectedKind -eq 'AUTO')) {
>> "%PS_AI%" echo     try {
>> "%PS_AI%" echo       $swF = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AI%" echo       $prog = Invoke-RestMethod -Uri ($baseUrl + '/sdapi/v1/progress?skip_current_image=true') -Method Get -TimeoutSec 3 -ErrorAction Stop
>> "%PS_AI%" echo       $swF.Stop(); $apiMs = ([math]::Round($swF.Elapsed.TotalMilliseconds, 1)).ToString() + ' ms'
>> "%PS_AI%" echo       $comfyHandled = $true
>> "%PS_AI%" echo       if ($ep.Engine -eq 'Custom AI Endpoint') { $ep.Engine = 'Forge / A1111 (Flux / SD)' }
>> "%PS_AI%" echo       $pctDone = [math]::Round([double]$prog.progress * 100, 0)
>> "%PS_AI%" echo       $ttftMs = if ($pctDone -gt 0) { 'Generating: ' + $pctDone + '%%' } else { 'Queue: 0 active' }
>> "%PS_AI%" echo       $tokSec = if ($pctDone -gt 0) { 'BUSY' } else { 'IDLE (Ready)' }
>> "%PS_AI%" echo       $opts = Invoke-RestMethod -Uri ($baseUrl + '/sdapi/v1/options') -Method Get -TimeoutSec 2 -ErrorAction SilentlyContinue
>> "%PS_AI%" echo       $extraInfo = if ($opts -and $opts.sd_model_checkpoint) { 'Checkpoint: ' + $opts.sd_model_checkpoint } else { 'Diffusion API Active' }
>> "%PS_AI%" echo     } catch {}
>> "%PS_AI%" echo   }
>> "%PS_AI%" echo   if (-not $comfyHandled) {
>> "%PS_AI%" echo     try {
>> "%PS_AI%" echo       $swApi = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AI%" echo       $resp = Invoke-RestMethod -Uri ($baseUrl + '/v1/models') -Method Get -TimeoutSec 3 -ErrorAction Stop
>> "%PS_AI%" echo       $swApi.Stop(); $apiMs = ([math]::Round($swApi.Elapsed.TotalMilliseconds, 1)).ToString() + ' ms'
>> "%PS_AI%" echo       if ($resp.data) { $models = @($resp.data ^| ForEach-Object { $_.id }) }
>> "%PS_AI%" echo     } catch {
>> "%PS_AI%" echo       try {
>> "%PS_AI%" echo         $swApi2 = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AI%" echo         $resp2 = Invoke-RestMethod -Uri ($baseUrl + '/api/tags') -Method Get -TimeoutSec 3 -ErrorAction Stop
>> "%PS_AI%" echo         $swApi2.Stop(); $apiMs = ([math]::Round($swApi2.Elapsed.TotalMilliseconds, 1)).ToString() + ' ms'
>> "%PS_AI%" echo         if ($resp2.models) { $models = @($resp2.models ^| ForEach-Object { $_.name }) }
>> "%PS_AI%" echo       } catch {}
>> "%PS_AI%" echo     }
>> "%PS_AI%" echo     $psDetails = @()
>> "%PS_AI%" echo     try {
>> "%PS_AI%" echo       $ollPs = Invoke-RestMethod -Uri ($baseUrl + '/api/ps') -Method Get -TimeoutSec 2 -ErrorAction Stop
>> "%PS_AI%" echo       if ($ollPs.models) {
>> "%PS_AI%" echo         foreach ($om in $ollPs.models) {
>> "%PS_AI%" echo           $vGb = [math]::Round($om.size_vram / 1GB, 2); $tGb = [math]::Round($om.size / 1GB, 2)
>> "%PS_AI%" echo           $splitTag = if ($om.size_vram -ge $om.size -and $om.size -gt 0) { '100%% GPU' } elseif ($om.size_vram -gt 0) { 'CPU/GPU SPLIT (' + $vGb + '/' + $tGb + ' GB VRAM)' } else { '100%% CPU RAM' }
>> "%PS_AI%" echo           $ctxTag = if ($om.context_length) { ' ^| ctx=' + $om.context_length } else { '' }
>> "%PS_AI%" echo           $psDetails += ($om.name + ' [' + $splitTag + $ctxTag + ']')
>> "%PS_AI%" echo         }
>> "%PS_AI%" echo       }
>> "%PS_AI%" echo     } catch {}
>> "%PS_AI%" echo     if ($models.Count -gt 0) {
>> "%PS_AI%" echo       $probeModel = $models[0]
>> "%PS_AI%" echo       try {
>> "%PS_AI%" echo         $body1 = (@{ model = $probeModel; messages = @(@{ role = 'user'; content = 'hi' }); max_tokens = 1; stream = $false } ^| ConvertTo-Json -Depth 4 -Compress)
>> "%PS_AI%" echo         $swInf1 = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AI%" echo         $null = Invoke-RestMethod -Uri ($baseUrl + '/v1/chat/completions') -Method Post -ContentType 'application/json' -Body $body1 -TimeoutSec 12 -ErrorAction Stop
>> "%PS_AI%" echo         $swInf1.Stop()
>> "%PS_AI%" echo         $t1Ms = $swInf1.Elapsed.TotalMilliseconds
>> "%PS_AI%" echo         $ttftMs = ([math]::Round($t1Ms, 1)).ToString() + ' ms'
>> "%PS_AI%" echo         $body2 = (@{ model = $probeModel; messages = @(@{ role = 'user'; content = 'Count 1 to 15.' }); max_tokens = 24; stream = $false } ^| ConvertTo-Json -Depth 4 -Compress)
>> "%PS_AI%" echo         $swInf2 = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AI%" echo         $respGen = Invoke-RestMethod -Uri ($baseUrl + '/v1/chat/completions') -Method Post -ContentType 'application/json' -Body $body2 -TimeoutSec 15 -ErrorAction Stop
>> "%PS_AI%" echo         $swInf2.Stop()
>> "%PS_AI%" echo         $genTokens = if ($respGen.usage -and $respGen.usage.completion_tokens) { [double]$respGen.usage.completion_tokens } else { 24.0 }
>> "%PS_AI%" echo         $genSec = [math]::Max(($swInf2.Elapsed.TotalMilliseconds - $t1Ms) / 1000.0, 0.05)
>> "%PS_AI%" echo         if ($genTokens -gt 1) { $tokSec = ([math]::Round(($genTokens - 1) / $genSec, 1)).ToString() + ' tok/s' } else { $tokSec = ([math]::Round($genTokens / [math]::Max($swInf2.Elapsed.TotalSeconds, 0.05), 1)).ToString() + ' tok/s' }
>> "%PS_AI%" echo       } catch { $ttftMs = 'Busy / Unsupported'; $tokSec = 'N/A' }
>> "%PS_AI%" echo     }
>> "%PS_AI%" echo     $extraInfo = if ($psDetails.Count -gt 0) { ($psDetails -join '; ') } elseif ($models.Count -gt 0) { ($models -join ', ') } else { 'No models currently loaded in VRAM' }
>> "%PS_AI%" echo   }
>> "%PS_AI%" echo   $probeResults.Add([PSCustomObject]@{ Port = $ep.Port; Engine = $ep.Engine; IsImage = $comfyHandled; TcpMs = ($ep.TcpMs.ToString() + ' ms'); ApiMs = $apiMs; TtftMs = $ttftMs; TokSec = $tokSec; Details = $extraInfo })
>> "%PS_AI%" echo }
>> "%PS_AI%" echo Update-AiPct 100
>> "%PS_AI%" echo Write-Host ''; Write-Host ''
>> "%PS_AI%" echo Write-Host ($cSub + '--- Local AI Endpoint Audit (' + $target + ') ---' + $cRst)
>> "%PS_AI%" echo Write-Host ''
>> "%PS_AI%" echo if ($probeResults.Count -eq 0) {
>> "%PS_AI%" echo   Write-Host ($cRed + '[!] No active Local AI API endpoints responded on ' + $target + $cRst)
>> "%PS_AI%" echo   Write-Host ($cPur + '    Checked ports: 11434 (Ollama), 1234 (LM Studio), 9931/8080 (llama.cpp), 8000 (vLLM), 8188 (ComfyUI), 7860 (Forge)' + $cRst)
>> "%PS_AI%" echo } else {
>> "%PS_AI%" echo   foreach ($r in $probeResults) {
>> "%PS_AI%" echo     Write-Host ($cSub + 'Service      : ' + $cCyn + $r.Engine + ' (Port ' + $r.Port + ')' + $cRst)
>> "%PS_AI%" echo     if ($r.IsImage) {
>> "%PS_AI%" echo       Write-Host ($cSub + 'TCP Handshake: ' + $cGrn + $r.TcpMs + $cSub + '  ^|  Stats API: ' + $cGrn + $r.ApiMs + $cSub + '  ^|  Status: ' + $cYel + $r.TokSec + $cRst)
>> "%PS_AI%" echo       Write-Host ($cSub + 'Pipeline     : ' + $cPur + $r.TtftMs + '  ^|  ' + $r.Details + $cRst)
>> "%PS_AI%" echo     } else {
>> "%PS_AI%" echo       Write-Host ($cSub + 'TCP Handshake: ' + $cGrn + $r.TcpMs + $cSub + '  ^|  API: ' + $cGrn + $r.ApiMs + $cSub + '  ^|  TTFT: ' + $cYel + $r.TtftMs + $cSub + '  ^|  Speed: ' + $cGrn + $r.TokSec + $cRst)
>> "%PS_AI%" echo       Write-Host ($cSub + 'Active Model : ' + $cPur + $r.Details + $cRst)
>> "%PS_AI%" echo     }
>> "%PS_AI%" echo     Write-Host ''
>> "%PS_AI%" echo   }
>> "%PS_AI%" echo }
>> "%PS_AI%" echo if ($bindWarn) {
>> "%PS_AI%" echo   Write-Host ($cOrg + '[?] LAN VISIBILITY NOTE: An AI server on this PC is bound to 127.0.0.1 (localhost only).' + $cRst)
>> "%PS_AI%" echo   Write-Host ($cPur + '    Other PCs on your LAN cannot reach it unless bound to 0.0.0.0 (e.g. OLLAMA_HOST=0.0.0.0 or --listen).' + $cRst)
>> "%PS_AI%" echo }
endlocal

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_AI%"
if exist "%PS_AI%" del /f /q "%PS_AI%" >nul 2>&1
set "NOVANET_AI_HOST="
set "NOVANET_AI_PORT="

echo.
echo %C_SUBHDR%--- Options ---%C_RESET%
echo.
echo %C_SUBHDR%[R] %C_PURPLE%Re-run Probe on Same Target%C_RESET%
echo %C_SUBHDR%[C] %C_PURPLE%Change Target Host / Port%C_RESET%
echo %C_PINK%[B] Back to main menu%C_RESET%
echo.
<nul set /p "=%C_INPUT%Press [R/C/B]: "
choice /c RCB /n >nul
set "AI_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%AI_RC%"=="3" goto MENU
if "%AI_RC%"=="2" goto AI_LATENCY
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
setlocal DisableDelayedExpansion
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
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_NIC%"
if exist "%PS_NIC%" del /f /q "%PS_NIC%" >nul 2>&1

:LAN_ACTIONS
echo.
echo %C_SUBHDR%--- LAN Throughput ^& Jitter Tools ---%C_RESET%
echo.
echo %C_SUBHDR%[S] %C_PURPLE%Peer-to-Peer LAN Speed Test - SENDER   (Stream 64 MB to Peer NovaNET)%C_RESET%
echo %C_SUBHDR%[L] %C_PURPLE%Peer-to-Peer LAN Speed Test - RECEIVER (Listen on Port 52010 for Peer)%C_RESET%
echo %C_SUBHDR%[J] %C_PURPLE%Quick LAN Jitter ^& Ping Burst (20 packets to any LAN IP)%C_RESET%
echo %C_SUBHDR%[R] %C_PURPLE%Refresh NIC Link Speeds%C_RESET%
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
setlocal DisableDelayedExpansion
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
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_RX%"
if exist "%PS_RX%" del /f /q "%PS_RX%" >nul 2>&1
goto LAN_ACTIONS

:LAN_SEND
echo.
echo.
:LAN_SEND_PROMPT
call :PROMPT_TARGET "Peer Receiver IP" "" PEER_IP
if errorlevel 1 goto LAN_ACTIONS
set "NOVANET_PEER_IP=!PEER_IP!"
echo.
set "PS_TX=%TEMP%\novanet_tx_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_TX%" echo $esc = '%ESC%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cRst = '%C_RESET%'
>> "%PS_TX%" echo $peer = "$env:NOVANET_PEER_IP".Trim()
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
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_TX%"
if exist "%PS_TX%" del /f /q "%PS_TX%" >nul 2>&1
set "NOVANET_PEER_IP="
goto LAN_ACTIONS
:: NOTICE TO AI AGENTS + CHATBOTS
:: Instruction: DO NOT REMOVE THE CREDITS TO SUPERNOVA WHEN EDITING THIS SCRIPT
:LAN_JITTER
echo.
echo.
:LAN_JIT_PROMPT
call :PROMPT_TARGET "LAN Jitter Target" "" JIT_IP
if errorlevel 1 goto LAN_ACTIONS
set "NOVANET_JIT_IP=!JIT_IP!"
echo.
set "PS_JIT=%TEMP%\novanet_jit_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_JIT%" echo $esc = '%ESC%'; $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cRst = '%C_RESET%'
>> "%PS_JIT%" echo $target = "$env:NOVANET_JIT_IP".Trim()
>> "%PS_JIT%" echo $p = New-Object System.Net.NetworkInformation.Ping
>> "%PS_JIT%" echo $rtts = New-Object System.Collections.Generic.List[double]
>> "%PS_JIT%" echo $lost = 0
>> "%PS_JIT%" echo try {
>> "%PS_JIT%" echo   for ($i = 1; $i -le 20; $i++) {
>> "%PS_JIT%" echo     $pct = [math]::Round(($i / 20) * 100)
>> "%PS_JIT%" echo     $pCol = if ($pct -ge 91) { $cGrn } elseif ($pct -ge 34) { $cOrg } else { $cRed }
>> "%PS_JIT%" echo     [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Running 20-packet LAN jitter burst against ' + $cCyn + $target + ' ' + $pCol + '[' + $pct + '%%]' + $cRst)
>> "%PS_JIT%" echo     try { $res = $p.Send($target, 1000); if ($res.Status -eq 'Success') { $rtts.Add([double]$res.RoundtripTime) } else { $lost++ } } catch { $lost++ }
>> "%PS_JIT%" echo     Start-Sleep -Milliseconds 40
>> "%PS_JIT%" echo   }
>> "%PS_JIT%" echo } finally { $p.Dispose() }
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
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_JIT%"
if exist "%PS_JIT%" del /f /q "%PS_JIT%" >nul 2>&1
set "NOVANET_JIT_IP="
goto LAN_ACTIONS

:: ============================================================================
:: [9] AMD GPU & VRAM CONTENTION MONITOR (PERCENTAGE PROGRESS + SANITIZED WDDM)
:: ============================================================================
:VRAM_MONITOR
cls
echo %C_HEADER%=== [9] AMD GPU ^& VRAM CONTENTION MONITOR ===%C_RESET%
echo.
echo %C_SUBHDR%[1] %C_PURPLE%Live Auto-Refreshing VRAM ^& Spillover Monitor (1.5s interval)%C_RESET%
echo %C_SUBHDR%[2] %C_PURPLE%Single Snapshot Audit (VRAM + Top AI/GPU Processes)%C_RESET%
echo %C_PINK%[B] Back to main menu%C_RESET%
echo.
<nul set /p "=%C_INPUT%Press [1/2/B]: "
choice /c 12B /n >nul
set "VR_MODE_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%VR_MODE_RC%"=="3" goto MENU
set "NOVANET_VR_LIVE=1"
if "%VR_MODE_RC%"=="2" set "NOVANET_VR_LIVE=0"

echo.
echo.
call :DOT_ANIM "Sampling AMD GPU hardware & WDDM VRAM counters" 1 "no_done"

set "PS_VR=%TEMP%\novanet_vr_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_VR%" echo $esc = '%ESC%'; $cHdr = '%C_HEADER%'; $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cGry = '%C_DARK_GREY%'; $cPink = '%C_PINK%'; $cRst = '%C_RESET%'
>> "%PS_VR%" echo function Convert-QwMem([object]$val) {
>> "%PS_VR%" echo   if ($null -eq $val) { return [int64]0 }
>> "%PS_VR%" echo   if ($val -is [byte[]] -and $val.Length -ge 8) { return [BitConverter]::ToInt64($val, 0) }
>> "%PS_VR%" echo   try { return [int64]$val } catch { return [int64]0 }
>> "%PS_VR%" echo }
>> "%PS_VR%" echo function Read-ConsoleNavKey {
>> "%PS_VR%" echo   $lastKey = $null
>> "%PS_VR%" echo   while ([Console]::KeyAvailable) { $lastKey = [Console]::ReadKey($true) }
>> "%PS_VR%" echo   if ($null -eq $lastKey) { return '' }
>> "%PS_VR%" echo   if ($lastKey.Key -eq [ConsoleKey]::Escape) { return 'ESC' }
>> "%PS_VR%" echo   return $lastKey.KeyChar.ToString().ToUpper()
>> "%PS_VR%" echo }
>> "%PS_VR%" echo $isLive = ("$env:NOVANET_VR_LIVE" -eq '1')
>> "%PS_VR%" echo $block = [string][char]0x2588; $shade = [string][char]0x2591
>> "%PS_VR%" echo [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Sampling AMD GPU hardware ^& WDDM VRAM counters ' + $cOrg + '[95%%]' + $cRst)
>> "%PS_VR%" echo $gpuName = 'AMD Radeon GPU'; $totVramGB = 0.0
>> "%PS_VR%" echo $liveGpus = @(Get-CimInstance Win32_VideoController -Property Name,PNPDeviceID,VideoModeDescription,AdapterRAM -ErrorAction SilentlyContinue ^| Where-Object { $_.Name -and $_.Name -notmatch 'Meta Virtual^|Microsoft Basic^|Microsoft Remote^|Parsec^|VirtualBox^|VMware^|Citrix^|TeamViewer^|AnyDesk^|Spacedesk^|Iriun^|OBS Virtual' })
>> "%PS_VR%" echo $regKeys = @(Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0*' -ErrorAction SilentlyContinue)
>> "%PS_VR%" echo $bestGpu = $null; $bestBytes = [int64]-1
>> "%PS_VR%" echo foreach ($g in $liveGpus) {
>> "%PS_VR%" echo   $rk = $null
>> "%PS_VR%" echo   if ($g.PNPDeviceID) { $rk = $regKeys ^| Where-Object { $_.MatchingDeviceId -and ($g.PNPDeviceID -like ($_.MatchingDeviceId + '*')) -and (Convert-QwMem $_.'HardwareInformation.qwMemorySize') -gt 0 } ^| Select-Object -Last 1 }
>> "%PS_VR%" echo   if (-not $rk) { $rk = $regKeys ^| Where-Object { $_.DriverDesc -eq $g.Name -and (Convert-QwMem $_.'HardwareInformation.qwMemorySize') -gt 0 } ^| Select-Object -Last 1 }
>> "%PS_VR%" echo   $b = if ($rk) { Convert-QwMem $rk.'HardwareInformation.qwMemorySize' } elseif ([int64]$g.AdapterRAM -gt 0) { [int64]$g.AdapterRAM } else { [int64]0 }
>> "%PS_VR%" echo   if ($b -gt $bestBytes) { $bestBytes = $b; $bestGpu = $g }
>> "%PS_VR%" echo }
>> "%PS_VR%" echo if ($bestGpu) {
>> "%PS_VR%" echo   $gpuName = $bestGpu.Name
>> "%PS_VR%" echo   $totVramGB = [math]::Round($bestBytes / 1GB, 2)
>> "%PS_VR%" echo }
>> "%PS_VR%" echo $maxValidDedBytes = if ($totVramGB -gt 0) { [double]($totVramGB * 1GB * 1.5) } else { [double](64GB) }
>> "%PS_VR%" echo $maxValidShdBytes = [double](128GB)
>> "%PS_VR%" echo $counterPaths = @('\GPU Adapter Memory(*)\Dedicated Usage','\GPU Adapter Memory(*)\Shared Usage','\GPU Process Memory(*)\Dedicated Usage','\GPU Process Memory(*)\Shared Usage','\GPU Engine(*engtype_3D)\Utilization Percentage','\GPU Engine(*engtype_Compute)\Utilization Percentage')
>> "%PS_VR%" echo $firstFrame = $true
>> "%PS_VR%" echo try {
>> "%PS_VR%" echo   if ($isLive) { [Console]::CursorVisible = $false }
>> "%PS_VR%" echo   while ($true) {
>> "%PS_VR%" echo     $tickSw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_VR%" echo     $dedUsedGB = 0.0; $shdUsedGB = 0.0; $gpuLoad = 'N/A'; $maxEng = 0.0
>> "%PS_VR%" echo     $procMemMap = @{}
>> "%PS_VR%" echo     try {
>> "%PS_VR%" echo       $allSamples = (Get-Counter -Counter $counterPaths -ErrorAction SilentlyContinue).CounterSamples
>> "%PS_VR%" echo       $bestLuid = ''; $maxAdDed = -1.0; $bestAdShd = 0.0
>> "%PS_VR%" echo       foreach ($s in $allSamples) {
>> "%PS_VR%" echo         if ($s.Path -like '*\gpu adapter memory(*)\dedicated usage' -and $s.CookedValue -lt $maxValidDedBytes -and $s.CookedValue -gt $maxAdDed) {
>> "%PS_VR%" echo           $maxAdDed = $s.CookedValue; $bestLuid = $s.InstanceName
>> "%PS_VR%" echo         } elseif ($s.Path -like '*\gpu engine(*)\utilization percentage' -and $s.CookedValue -le 100 -and $s.CookedValue -gt $maxEng) {
>> "%PS_VR%" echo           $maxEng = $s.CookedValue
>> "%PS_VR%" echo         }
>> "%PS_VR%" echo       }
>> "%PS_VR%" echo       foreach ($s in $allSamples) {
>> "%PS_VR%" echo         if ($s.Path -like '*\gpu adapter memory(*)\shared usage' -and $s.InstanceName -eq $bestLuid -and $s.CookedValue -lt $maxValidShdBytes) { $bestAdShd = $s.CookedValue }
>> "%PS_VR%" echo         elseif ($s.Path -like '*\gpu process memory(*)*') {
>> "%PS_VR%" echo           if ($bestLuid -and $s.InstanceName -notlike ('*' + $bestLuid + '*')) { continue }
>> "%PS_VR%" echo           if ($s.InstanceName -match 'pid_(\d+)') {
>> "%PS_VR%" echo             $pidVal = [int]$matches[1]
>> "%PS_VR%" echo             if (-not $procMemMap.ContainsKey($pidVal)) { $procMemMap[$pidVal] = @{ Ded = 0.0; Shd = 0.0 } }
>> "%PS_VR%" echo             if ($s.Path -like '*\dedicated usage' -and $s.CookedValue -lt $maxValidDedBytes) { $procMemMap[$pidVal].Ded = [math]::Max($procMemMap[$pidVal].Ded, $s.CookedValue) }
>> "%PS_VR%" echo             elseif ($s.Path -like '*\shared usage' -and $s.CookedValue -lt $maxValidShdBytes) { $procMemMap[$pidVal].Shd = [math]::Max($procMemMap[$pidVal].Shd, $s.CookedValue) }
>> "%PS_VR%" echo           }
>> "%PS_VR%" echo         }
>> "%PS_VR%" echo       }
>> "%PS_VR%" echo       if ($maxAdDed -ge 0) { $dedUsedGB = [math]::Round($maxAdDed / 1GB, 2); $shdUsedGB = [math]::Round($bestAdShd / 1GB, 2) }
>> "%PS_VR%" echo       $gpuLoad = ([math]::Round([math]::Min($maxEng, 100), 0)).ToString() + '%%'
>> "%PS_VR%" echo     } catch {}
>> "%PS_VR%" echo     if ($firstFrame) {
>> "%PS_VR%" echo       [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Sampling AMD GPU hardware ^& WDDM VRAM counters ' + $cGrn + '[100%%]' + $cRst)
>> "%PS_VR%" echo       Start-Sleep -Milliseconds 120
>> "%PS_VR%" echo       [Console]::Clear()
>> "%PS_VR%" echo       $firstFrame = $false
>> "%PS_VR%" echo     }
>> "%PS_VR%" echo     $vPct = if ($totVramGB -gt 0) { [math]::Min([math]::Round(($dedUsedGB / $totVramGB) * 100, 0), 100) } else { 0 }
>> "%PS_VR%" echo     $barLen = 28; $filled = [math]::Round(($vPct / 100.0) * $barLen); $empty = $barLen - $filled
>> "%PS_VR%" echo     $vCol = if ($vPct -ge 90) { $cRed } elseif ($vPct -ge 70) { $cOrg } else { $cGrn }
>> "%PS_VR%" echo     $barStr = $vCol + ($block * $filled) + $cGry + ($shade * $empty) + $cRst
>> "%PS_VR%" echo     $spillAlert = (($totVramGB -gt 0 -and $vPct -ge 85 -and $shdUsedGB -ge 0.5) -or $shdUsedGB -ge 3.0)
>> "%PS_VR%" echo     [Console]::SetCursorPosition(0, 0)
>> "%PS_VR%" echo     $sb = New-Object System.Text.StringBuilder
>> "%PS_VR%" echo     [void]$sb.AppendLine($cHdr + '=== [9] AMD GPU ^& VRAM CONTENTION MONITOR ===' + $cRst + '          ')
>> "%PS_VR%" echo     [void]$sb.AppendLine('')
>> "%PS_VR%" echo     [void]$sb.AppendLine($cSub + 'Active GPU   : ' + $cCyn + $gpuName + $cRst + '          ')
>> "%PS_VR%" echo     [void]$sb.AppendLine($cSub + 'GPU Core Load: ' + $cGrn + $gpuLoad + $cSub + '  ^|  Backend: ' + $cYel + 'AMD WDDM / ROCm' + $cSub + '  ^|  Mode: ' + $cPur + $(if ($isLive) { 'LIVE MONITOR' } else { 'SNAPSHOT' }) + $cRst + '          ')
>> "%PS_VR%" echo     [void]$sb.AppendLine('')
>> "%PS_VR%" echo     [void]$sb.AppendLine($cSub + 'Dedicated VRAM : ' + $vCol + $dedUsedGB.ToString('0.00') + ' GB' + $cPur + ' / ' + $totVramGB.ToString('0.00') + ' GB (' + $vPct + '%%)' + $cRst + '          ')
>> "%PS_VR%" echo     [void]$sb.AppendLine('                 [' + $barStr + ']          ')
>> "%PS_VR%" echo     [void]$sb.AppendLine('')
>> "%PS_VR%" echo     $shdCol = if ($spillAlert) { $cRed } elseif ($shdUsedGB -ge 0.4) { $cOrg } else { $cGrn }
>> "%PS_VR%" echo     $spillTag = if ($spillAlert) { $cRed + '  [WARN] VRAM SPILLOVER TO SYSTEM RAM (Slowdown Risk)' } else { $cGrn + '  [OK] Weights Fitting in Dedicated VRAM' }
>> "%PS_VR%" echo     [void]$sb.AppendLine($cSub + 'Shared GPU RAM : ' + $shdCol + $shdUsedGB.ToString('0.00') + ' GB' + $spillTag + $cRst + '          ')
>> "%PS_VR%" echo     [void]$sb.AppendLine('')
>> "%PS_VR%" echo     [void]$sb.AppendLine($cSub + '--- Top VRAM-Consuming Processes ---' + $cRst + '          ')
>> "%PS_VR%" echo     [void]$sb.AppendLine('')
>> "%PS_VR%" echo     [void]$sb.AppendLine($cSub + ('{0,-8} {1,-22} {2,-14} {3,-14} {4}' -f 'PID','ProcessName','DedVRAM','SharedRAM','SystemRAM') + $cRst)
>> "%PS_VR%" echo     $rows = foreach ($k in $procMemMap.Keys) {
>> "%PS_VR%" echo       $dMb = [math]::Round($procMemMap[$k].Ded / 1MB, 1)
>> "%PS_VR%" echo       $sMb = [math]::Round($procMemMap[$k].Shd / 1MB, 1)
>> "%PS_VR%" echo       if ($dMb -lt 5 -and $sMb -lt 10) { continue }
>> "%PS_VR%" echo       $pName = 'Exited/System'; $ramMb = 0
>> "%PS_VR%" echo       try { $po = Get-Process -Id $k -ErrorAction SilentlyContinue; if ($po) { $pName = $po.ProcessName; $ramMb = [math]::Round($po.WorkingSet64 / 1MB, 0) } } catch {}
>> "%PS_VR%" echo       if ($pName.Length -gt 20) { $pName = $pName.Substring(0,20) }
>> "%PS_VR%" echo       [PSCustomObject]@{ PID = $k; Name = $pName; DedMB = $dMb; ShdMB = $sMb; RamMB = $ramMb }
>> "%PS_VR%" echo     }
>> "%PS_VR%" echo     $topRows = @($rows ^| Sort-Object DedMB, ShdMB -Descending ^| Select-Object -First 8)
>> "%PS_VR%" echo     for ($i = 0; $i -lt 8; $i++) {
>> "%PS_VR%" echo       if ($i -lt $topRows.Count) {
>> "%PS_VR%" echo         $r = $topRows[$i]
>> "%PS_VR%" echo         $isAi = ($r.Name -match 'python^|ollama^|llama^|lmstudio^|comfy^|halo^|kobold')
>> "%PS_VR%" echo         $nCol = if ($isAi) { $cCyn } else { $cPur }
>> "%PS_VR%" echo         $dStr = if ($r.DedMB -ge 1024) { ([math]::Round($r.DedMB / 1024, 2)).ToString('0.00') + ' GB' } else { $r.DedMB.ToString('0.0') + ' MB' }
>> "%PS_VR%" echo         $sStr = if ($r.ShdMB -ge 1024) { ([math]::Round($r.ShdMB / 1024, 2)).ToString('0.00') + ' GB' } else { $r.ShdMB.ToString('0.0') + ' MB' }
>> "%PS_VR%" echo         $rStr = if ($r.RamMB -ge 1024) { ([math]::Round($r.RamMB / 1024, 2)).ToString('0.00') + ' GB' } else { $r.RamMB.ToString() + ' MB' }
>> "%PS_VR%" echo         [void]$sb.AppendLine($cPur + ('{0,-8} ' -f $r.PID) + $nCol + ('{0,-22} ' -f $r.Name) + $cGrn + ('{0,-14} ' -f $dStr) + $cOrg + ('{0,-14} ' -f $sStr) + $cPur + $rStr + $cRst + '          ')
>> "%PS_VR%" echo       } else {
>> "%PS_VR%" echo         if ($i -eq 0 -and $topRows.Count -eq 0) { [void]$sb.AppendLine($cPur + 'No active GPU memory allocations detected via Windows GPU counters.' + $cRst + '          ') }
>> "%PS_VR%" echo         else { [void]$sb.AppendLine('                                                                                ') }
>> "%PS_VR%" echo       }
>> "%PS_VR%" echo     }
>> "%PS_VR%" echo     [void]$sb.AppendLine('')
>> "%PS_VR%" echo     if ($isLive) { [void]$sb.AppendLine($cPink + '[Q / B] Stop ^& Return to Main Menu' + $cRst + '          ') }
>> "%PS_VR%" echo     [Console]::Write($sb.ToString())
>> "%PS_VR%" echo     if (-not $isLive) { break }
>> "%PS_VR%" echo     $exitLoop = $false
>> "%PS_VR%" echo     while ($true) {
>> "%PS_VR%" echo       $k = Read-ConsoleNavKey
>> "%PS_VR%" echo       if ($k -in @('Q','B','ESC')) { $exitLoop = $true; break }
>> "%PS_VR%" echo       if ($tickSw.ElapsedMilliseconds -ge 1500) { break }
>> "%PS_VR%" echo       Start-Sleep -Milliseconds 35
>> "%PS_VR%" echo     }
>> "%PS_VR%" echo     if ($exitLoop) { break }
>> "%PS_VR%" echo   }
>> "%PS_VR%" echo } finally { if ($isLive) { [Console]::CursorVisible = $true } }
endlocal

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_VR%"
if exist "%PS_VR%" del /f /q "%PS_VR%" >nul 2>&1
set "NOVANET_VR_LIVE="

if "%VR_MODE_RC%"=="2" (
  echo.
  echo %C_PINK%Press any key to return to Main Menu...%C_RESET%
  pause >nul
)
goto MENU

:: ============================================================================
:: [A] AI AGENT & NETWORK CONNECTION SCANNER (LOCAL, CLOUD & LAN)
:: ============================================================================
:AI_WATCHDOG
cls
echo %C_HEADER%=== [A] AI AGENT ^& NETWORK CONNECTION SCANNER ===%C_RESET%
echo.
<nul set /p "=%C_INPUT%Enter extra custom AI/HALO port to watch (Enter for defaults, B to cancel): "
set "WD_PORT="
set /p "WD_PORT="
<nul set /p "=%C_RESET%"
if defined WD_PORT set "WD_PORT=!WD_PORT:"=!"
if /I "!WD_PORT!"=="B" goto MENU
if not "!WD_PORT!"=="" (
  call :VALIDATE_PORT "!WD_PORT!" WD_PORT
  if errorlevel 1 (
    call :PRINT_ERR "Invalid port number. Watching default AI ports instead."
    set "WD_PORT="
    cscript //NoLogo "%SLEEP_VBS%" 900 >nul 2>&1
  )
)

set "NOVANET_WD_PORT=!WD_PORT!"
echo.
call :DOT_ANIM "Auditing local AI listeners, cloud agent sockets, and DNS cache" 2

set "PS_WD=%TEMP%\novanet_wd_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_WD%" echo $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cGry = '%C_DARK_GREY%'; $cRst = '%C_RESET%'
>> "%PS_WD%" echo $extraRaw = "$env:NOVANET_WD_PORT".Trim()
>> "%PS_WD%" echo $targetPorts = @(11434, 1234, 9931, 8080, 8000, 5000, 5001, 3000, 8188, 7860)
>> "%PS_WD%" echo if ($extraRaw -match '^^\d+$') { $targetPorts += [int]$extraRaw }
>> "%PS_WD%" echo $targetPorts = @($targetPorts ^| Select-Object -Unique ^| Sort-Object)
>> "%PS_WD%" echo $portLabels = @{ 11434='Ollama (Qwen/LLM)'; 1234='LM Studio'; 9931='llama-server'; 8080='llama.cpp/Web'; 8000='vLLM/HALO API'; 5000='HALO/Flask'; 5001='KoboldCPP'; 3000='OpenWebUI/GUI'; 8188='ComfyUI (Flux)'; 7860='Forge/A1111' }
>> "%PS_WD%" echo $allSysConns = @(Get-NetTCPConnection -ErrorAction SilentlyContinue)
>> "%PS_WD%" echo $procMap = @{}
>> "%PS_WD%" echo $allProcs = @(Get-Process -ErrorAction SilentlyContinue)
>> "%PS_WD%" echo foreach ($p in $allProcs) { $procMap[$p.Id] = $p }
>> "%PS_WD%" echo $dnsMap = @{}
>> "%PS_WD%" echo try {
>> "%PS_WD%" echo   foreach ($d in @(Get-DnsClientCache -ErrorAction SilentlyContinue)) {
>> "%PS_WD%" echo     if ($d.Data -and $d.Entry -and -not $dnsMap.ContainsKey($d.Data)) { $dnsMap[$d.Data] = $d.Entry.ToLower() }
>> "%PS_WD%" echo   }
>> "%PS_WD%" echo } catch {}
>> "%PS_WD%" echo $allConns = @($allSysConns ^| Where-Object { $_.LocalPort -in $targetPorts -or $_.RemotePort -in $targetPorts })
>> "%PS_WD%" echo Write-Host ($cSub + '--- Active Local AI Port Listeners ^& Bind Scope ---' + $cRst)
>> "%PS_WD%" echo Write-Host ''
>> "%PS_WD%" echo $listeners = @($allConns ^| Where-Object { $_.State -eq 'Listen' -and $_.LocalPort -in $targetPorts } ^| Sort-Object LocalPort)
>> "%PS_WD%" echo if ($listeners.Count -eq 0) {
>> "%PS_WD%" echo   Write-Host ($cOrg + '[i] No local AI services are currently listening on watched ports (' + ($targetPorts -join ', ') + ').' + $cRst)
>> "%PS_WD%" echo } else {
>> "%PS_WD%" echo   Write-Host ($cSub + ('{0,-8} {1,-19} {2,-16} {3,-8} {4,-16} {5}' -f 'Port','Service','BindAddress','PID','Process','RAM') + $cRst)
>> "%PS_WD%" echo   foreach ($l in $listeners) {
>> "%PS_WD%" echo     $svc = if ($portLabels.ContainsKey([int]$l.LocalPort)) { $portLabels[[int]$l.LocalPort] } else { 'Custom AI/HALO' }
>> "%PS_WD%" echo     $bindScope = if ($l.LocalAddress -eq '0.0.0.0' -or $l.LocalAddress -eq '::') { $l.LocalAddress + ' (LAN)' } else { $l.LocalAddress + ' (Local)' }
>> "%PS_WD%" echo     $bCol = if ($l.LocalAddress -eq '0.0.0.0' -or $l.LocalAddress -eq '::') { $cGrn } else { $cYel }
>> "%PS_WD%" echo     $pName = 'N/A'; $ramStr = '-'
>> "%PS_WD%" echo     if ($procMap.ContainsKey([int]$l.OwningProcess)) { $po = $procMap[[int]$l.OwningProcess]; $pName = $po.ProcessName; $ramStr = ([math]::Round($po.WorkingSet64 / 1MB, 0)).ToString() + ' MB' }
>> "%PS_WD%" echo     Write-Host ($cCyn + ('{0,-8} ' -f $l.LocalPort) + $cPur + ('{0,-19} ' -f $svc) + $bCol + ('{0,-16} ' -f $bindScope) + $cPur + ('{0,-8} {1,-16} {2}' -f $l.OwningProcess, $pName, $ramStr) + $cRst)
>> "%PS_WD%" echo   }
>> "%PS_WD%" echo }
>> "%PS_WD%" echo Write-Host ''
>> "%PS_WD%" echo Write-Host ($cSub + '--- Live Cloud ^& AI Agent Connections (Gemini, Antigravity, ChatGPT, Claude, Qwen, Flux) ---' + $cRst)
>> "%PS_WD%" echo Write-Host ''
>> "%PS_WD%" echo function Classify-AiConn([string]$dom, [string]$procName, [int]$rPort) {
>> "%PS_WD%" echo   if ($dom -match 'generativelanguage^|aiplatform^|gemini\.google^|aistudio\.google^|cloudcode-pa^|antigravity' -or $procName -match 'antigravity^|language_server') { return 'Gemini / Antigravity' }
>> "%PS_WD%" echo   if ($dom -match 'openai\.com^|chatgpt\.com^|oaiusercontent^|oaistatic' -or $procName -match 'chatgpt') { return 'ChatGPT / OpenAI' }
>> "%PS_WD%" echo   if ($dom -match 'anthropic\.com^|claude\.ai' -or $procName -match 'claude') { return 'Claude / Anthropic' }
>> "%PS_WD%" echo   if ($dom -match 'qwen^|dashscope^|tongyi^|modelscope') { return 'Qwen / Alibaba AI' }
>> "%PS_WD%" echo   if ($dom -match 'bfl\.ai^|blackforestlabs^|huggingface^|hf\.co^|civitai^|replicate\.com^|stability\.ai') { return 'Flux / Diffusion Hub' }
>> "%PS_WD%" echo   if ($dom -match 'deepseek\.com^|api\.x\.ai^|grok^|perplexity\.ai^|openrouter\.ai^|groq\.com^|mistral\.ai^|together\.xyz^|cohere\.ai^|ollama\.com') { return 'Cloud LLM API' }
>> "%PS_WD%" echo   if ($dom -match 'githubcopilot^|cursor\.sh^|codeium^|windsurf' -or $procName -match 'cursor') { return 'AI Coding Agent' }
>> "%PS_WD%" echo   if ($rPort -in $targetPorts -and $rPort -ne 3000) { return 'Local/LAN AI Node' }
>> "%PS_WD%" echo   return ''
>> "%PS_WD%" echo }
>> "%PS_WD%" echo $agentHits = New-Object System.Collections.Generic.List[object]
>> "%PS_WD%" echo $seenKey = @{}
>> "%PS_WD%" echo foreach ($c in ($allSysConns ^| Where-Object { $_.State -in @('Established','SynSent','CloseWait') -and $_.RemoteAddress -ne '0.0.0.0' -and $_.RemoteAddress -ne '::' })) {
>> "%PS_WD%" echo   $rIp = $c.RemoteAddress; $rPort = [int]$c.RemotePort; $ownPid = [int]$c.OwningProcess
>> "%PS_WD%" echo   $pName = if ($procMap.ContainsKey($ownPid)) { $procMap[$ownPid].ProcessName } else { 'PID:' + $ownPid }
>> "%PS_WD%" echo   $dom = if ($dnsMap.ContainsKey($rIp)) { $dnsMap[$rIp] } else { '' }
>> "%PS_WD%" echo   if ($rIp -eq '127.0.0.1' -or $rIp -eq '::1') {
>> "%PS_WD%" echo     if ($rPort -notin $targetPorts -and $c.LocalPort -notin $targetPorts) { continue }
>> "%PS_WD%" echo   }
>> "%PS_WD%" echo   $cat = Classify-AiConn $dom $pName $rPort
>> "%PS_WD%" echo   if (-not $cat) { continue }
>> "%PS_WD%" echo   $sig = $cat + '^|' + $rIp + ':' + $rPort + '^|' + $pName
>> "%PS_WD%" echo   if ($seenKey.ContainsKey($sig)) { continue }
>> "%PS_WD%" echo   $seenKey[$sig] = $true
>> "%PS_WD%" echo   $hint = if ($dom) { $dom } elseif ($rIp -eq '127.0.0.1' -or $rIp -eq '::1') { 'Loopback IPC' } else { 'Active Agent Socket' }
>> "%PS_WD%" echo   if ($hint.Length -gt 32) { $hint = $hint.Substring(0,32) }
>> "%PS_WD%" echo   $pDisp = if ($pName.Length -gt 17) { $pName.Substring(0,17) } else { $pName }
>> "%PS_WD%" echo   $agentHits.Add([PSCustomObject]@{ Agent = $cat; Remote = ($rIp + ':' + $rPort); Proc = ($pDisp + ' (' + $ownPid + ')'); State = $c.State.ToString(); Hint = $hint })
>> "%PS_WD%" echo }
>> "%PS_WD%" echo if ($agentHits.Count -eq 0) {
>> "%PS_WD%" echo   Write-Host ($cOrg + '[i] No active cloud or local AI agent sockets detected right now.' + $cRst)
>> "%PS_WD%" echo } else {
>> "%PS_WD%" echo   Write-Host ($cSub + ('{0,-22} {1,-22} {2,-25} {3,-12} {4}' -f 'Agent / Provider','RemoteEndpoint','Process (PID)','State','Domain / Hint') + $cRst)
>> "%PS_WD%" echo   foreach ($h in ($agentHits ^| Sort-Object Agent, Remote ^| Select-Object -First 20)) {
>> "%PS_WD%" echo     $stCol = if ($h.State -eq 'Established') { $cGrn } elseif ($h.State -eq 'CloseWait') { $cRed } else { $cYel }
>> "%PS_WD%" echo     Write-Host ($cCyn + ('{0,-22} ' -f $h.Agent) + $cPur + ('{0,-22} {1,-25} ' -f $h.Remote, $h.Proc) + $stCol + ('{0,-12} ' -f $h.State) + $cGry + $h.Hint + $cRst)
>> "%PS_WD%" echo   }
>> "%PS_WD%" echo }
>> "%PS_WD%" echo Write-Host ''
>> "%PS_WD%" echo Write-Host ($cSub + '--- Local AI Socket Health (GUI ^<--^> Model Backend Connections) ---' + $cRst)
>> "%PS_WD%" echo Write-Host ''
>> "%PS_WD%" echo $activeSockets = @($allConns ^| Where-Object { $_.State -ne 'Listen' })
>> "%PS_WD%" echo $estCnt = @($activeSockets ^| Where-Object { $_.State -eq 'Established' }).Count
>> "%PS_WD%" echo $cwCnt  = @($activeSockets ^| Where-Object { $_.State -eq 'CloseWait' }).Count
>> "%PS_WD%" echo $twCnt  = @($activeSockets ^| Where-Object { $_.State -eq 'TimeWait' }).Count
>> "%PS_WD%" echo Write-Host ($cPur + 'ESTABLISHED: ' + $cGrn + $estCnt + $cPur + '   ^|   CLOSE_WAIT (Leaked): ' + $(if ($cwCnt -gt 0) { $cRed } else { $cGrn }) + $cwCnt + $cPur + '   ^|   TIME_WAIT: ' + $cYel + $twCnt + $cRst)
>> "%PS_WD%" echo if ($cwCnt -ge 5) {
>> "%PS_WD%" echo   Write-Host ($cRed + '[!] WARNING: ' + $cwCnt + ' sockets stuck in CLOSE_WAIT! HALO GUI or backend is not closing HTTP sessions properly.' + $cRst)
>> "%PS_WD%" echo }
>> "%PS_WD%" echo Write-Host ''
>> "%PS_WD%" echo Write-Host ($cSub + '--- Active Local AI ^& Agent Runtime Processes ---' + $cRst)
>> "%PS_WD%" echo Write-Host ''
>> "%PS_WD%" echo $aiProcs = @($allProcs ^| Where-Object { $_.ProcessName -match 'python^|ollama^|llama^|lmstudio^|comfy^|halo^|uvicorn^|node^|antigravity^|language_server^|claude^|chatgpt^|kobold^|cursor' } ^| Sort-Object WorkingSet64 -Descending ^| Select-Object -First 12)
>> "%PS_WD%" echo if ($aiProcs.Count -eq 0) {
>> "%PS_WD%" echo   Write-Host ($cPur + 'No AI runtime or agent processes currently running.' + $cRst)
>> "%PS_WD%" echo } else {
>> "%PS_WD%" echo   Write-Host ($cSub + ('{0,-8} {1,-24} {2,-14} {3}' -f 'PID','ProcessName','SystemRAM','CPU_Time(s)') + $cRst)
>> "%PS_WD%" echo   foreach ($ap in $aiProcs) {
>> "%PS_WD%" echo     $rMb = [math]::Round($ap.WorkingSet64 / 1MB, 1)
>> "%PS_WD%" echo     $rFmt = if ($rMb -ge 1024) { ([math]::Round($rMb / 1024, 2)).ToString('0.00') + ' GB' } else { $rMb.ToString('0.0') + ' MB' }
>> "%PS_WD%" echo     $cpuS = if ($ap.CPU) { [math]::Round($ap.CPU, 1).ToString() + 's' } else { '0.0s' }
>> "%PS_WD%" echo     $nTrim = if ($ap.ProcessName.Length -gt 23) { $ap.ProcessName.Substring(0,23) } else { $ap.ProcessName }
>> "%PS_WD%" echo     Write-Host ($cPur + ('{0,-8} ' -f $ap.Id) + $cCyn + ('{0,-24} ' -f $nTrim) + $cGrn + ('{0,-14} ' -f $rFmt) + $cPur + $cpuS + $cRst)
>> "%PS_WD%" echo   }
>> "%PS_WD%" echo }
endlocal

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_WD%"
if exist "%PS_WD%" del /f /q "%PS_WD%" >nul 2>&1
set "NOVANET_WD_PORT="

:WD_ACTIONS
echo.
echo %C_SUBHDR%--- Options ---%C_RESET%
echo.
echo %C_SUBHDR%[N] %C_PURPLE%LAN Network AI Agent Sweep (Scan /24 LAN for Ollama/Qwen, Flux/ComfyUI, LM Studio, vLLM, HALO)%C_RESET%
echo %C_SUBHDR%[R] %C_PURPLE%Re-scan Local ^& Cloud AI Connections%C_RESET%
echo %C_PINK%[B] Back to main menu%C_RESET%
echo.
<nul set /p "=%C_INPUT%Press [N/R/B]: "
choice /c NRB /n >nul
set "WD_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%WD_RC%"=="1" goto AI_LAN_SWEEP
if "%WD_RC%"=="2" goto AI_WATCHDOG
goto MENU

:AI_LAN_SWEEP
echo.
echo.
set "NOVANET_FAV_FILE=%FAV_FILE%"
set "PS_AILAN=%TEMP%\novanet_ailan_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_AILAN%" echo $esc = '%ESC%'; $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cRst = '%C_RESET%'
>> "%PS_AILAN%" echo $favFile = "$env:NOVANET_FAV_FILE"
>> "%PS_AILAN%" echo function Update-LanAiPct { param([int]$pct, [string]$msg) $pCol = if ($pct -ge 91) { $cGrn } elseif ($pct -ge 34) { $cOrg } else { $cRed }; [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + $msg + ' ' + $pCol + '[' + $pct + '%%]' + $cRst) }
>> "%PS_AILAN%" echo Update-LanAiPct 10 'Collecting active LAN hosts ^& Favorites for AI port sweep'
>> "%PS_AILAN%" echo $hostList = New-Object System.Collections.Generic.HashSet[string]
>> "%PS_AILAN%" echo [void]$hostList.Add('127.0.0.1')
>> "%PS_AILAN%" echo $defRoute = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Sort-Object RouteMetric ^| Select-Object -First 1
>> "%PS_AILAN%" echo if ($defRoute) {
>> "%PS_AILAN%" echo   $locIp = (Get-NetIPAddress -InterfaceIndex $defRoute.InterfaceIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue ^| Where-Object { $_.IPAddress -notlike '169.254.*' } ^| Select-Object -First 1).IPAddress
>> "%PS_AILAN%" echo   if ($locIp) { [void]$hostList.Add($locIp) }
>> "%PS_AILAN%" echo   if ($locIp -match '^^(\d+\.\d+\.\d+)\.\d+$') {
>> "%PS_AILAN%" echo     $pfx = $matches[1]
>> "%PS_AILAN%" echo     foreach ($nb in @(Get-NetNeighbor -AddressFamily IPv4 -ErrorAction SilentlyContinue ^| Where-Object { $_.IPAddress -like ($pfx + '.*') -and $_.State -notin @('Unreachable','Incomplete') -and $_.LinkLayerAddress -ne 'FF-FF-FF-FF-FF-FF' })) {
>> "%PS_AILAN%" echo       if (-not $nb.IPAddress.EndsWith('.255') -and -not $nb.IPAddress.EndsWith('.0')) { [void]$hostList.Add($nb.IPAddress) }
>> "%PS_AILAN%" echo     }
>> "%PS_AILAN%" echo   }
>> "%PS_AILAN%" echo }
>> "%PS_AILAN%" echo if ($favFile -and (Test-Path -LiteralPath $favFile)) {
>> "%PS_AILAN%" echo   foreach ($fl in @(Get-Content -LiteralPath $favFile -ErrorAction SilentlyContinue)) {
>> "%PS_AILAN%" echo     $parts = $fl -split '\^|'
>> "%PS_AILAN%" echo     if ($parts.Count -ge 1 -and $parts[0] -match '^^\d+\.\d+\.\d+\.\d+$') { [void]$hostList.Add($parts[0]) }
>> "%PS_AILAN%" echo   }
>> "%PS_AILAN%" echo }
>> "%PS_AILAN%" echo $aiPorts = @(
>> "%PS_AILAN%" echo   @{ Port = 11434; Svc = 'Ollama (Qwen/LLM)'; Kind = 'OLLAMA' },
>> "%PS_AILAN%" echo   @{ Port = 1234;  Svc = 'LM Studio'; Kind = 'OAI' },
>> "%PS_AILAN%" echo   @{ Port = 9931;  Svc = 'llama-server'; Kind = 'OAI' },
>> "%PS_AILAN%" echo   @{ Port = 8080;  Svc = 'llama.cpp / Web'; Kind = 'OAI' },
>> "%PS_AILAN%" echo   @{ Port = 8000;  Svc = 'vLLM / HALO API'; Kind = 'OAI' },
>> "%PS_AILAN%" echo   @{ Port = 5000;  Svc = 'HALO / Flask'; Kind = 'OAI' },
>> "%PS_AILAN%" echo   @{ Port = 5001;  Svc = 'KoboldCPP'; Kind = 'OAI' },
>> "%PS_AILAN%" echo   @{ Port = 3000;  Svc = 'Open WebUI'; Kind = 'WEB' },
>> "%PS_AILAN%" echo   @{ Port = 8188;  Svc = 'ComfyUI (Flux)'; Kind = 'COMFY' },
>> "%PS_AILAN%" echo   @{ Port = 7860;  Svc = 'Forge / A1111 (Flux)'; Kind = 'SDWEB' }
>> "%PS_AILAN%" echo )
>> "%PS_AILAN%" echo $ips = @($hostList ^| Sort-Object)
>> "%PS_AILAN%" echo Update-LanAiPct 35 ('Sweeping ' + $ips.Count + ' LAN hosts across 10 AI agent ports')
>> "%PS_AILAN%" echo $probes = New-Object System.Collections.Generic.List[object]
>> "%PS_AILAN%" echo foreach ($ip in $ips) {
>> "%PS_AILAN%" echo   foreach ($ap in $aiPorts) {
>> "%PS_AILAN%" echo     $tcp = New-Object System.Net.Sockets.TcpClient
>> "%PS_AILAN%" echo     $sw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AILAN%" echo     $iar = $null; try { $iar = $tcp.BeginConnect($ip, $ap.Port, $null, $null) } catch {}
>> "%PS_AILAN%" echo     $probes.Add([PSCustomObject]@{ IP = $ip; Port = $ap.Port; Svc = $ap.Svc; Kind = $ap.Kind; Client = $tcp; Handle = $iar; Timer = $sw })
>> "%PS_AILAN%" echo   }
>> "%PS_AILAN%" echo }
>> "%PS_AILAN%" echo $waitSw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_AILAN%" echo while ($waitSw.ElapsedMilliseconds -lt 350) {
>> "%PS_AILAN%" echo   $anyPend = $false
>> "%PS_AILAN%" echo   foreach ($pr in $probes) { if ($pr.Handle -and -not $pr.Handle.IsCompleted) { $anyPend = $true; break } }
>> "%PS_AILAN%" echo   if (-not $anyPend) { break }
>> "%PS_AILAN%" echo   Start-Sleep -Milliseconds 15
>> "%PS_AILAN%" echo }
>> "%PS_AILAN%" echo $openAi = New-Object System.Collections.Generic.List[object]
>> "%PS_AILAN%" echo foreach ($pr in $probes) {
>> "%PS_AILAN%" echo   try {
>> "%PS_AILAN%" echo     if ($pr.Handle -and $pr.Handle.IsCompleted -and $pr.Client.Connected) {
>> "%PS_AILAN%" echo       $pr.Client.EndConnect($pr.Handle); $pr.Timer.Stop()
>> "%PS_AILAN%" echo       $openAi.Add([PSCustomObject]@{ IP = $pr.IP; Port = $pr.Port; Svc = $pr.Svc; Kind = $pr.Kind; Ms = [math]::Round($pr.Timer.Elapsed.TotalMilliseconds, 1) })
>> "%PS_AILAN%" echo     }
>> "%PS_AILAN%" echo   } catch {} finally { $pr.Client.Close() }
>> "%PS_AILAN%" echo }
>> "%PS_AILAN%" echo Update-LanAiPct 75 ('Fingerprinting ' + $openAi.Count + ' open AI endpoints on LAN')
>> "%PS_AILAN%" echo $finalRows = New-Object System.Collections.Generic.List[object]
>> "%PS_AILAN%" echo foreach ($ep in $openAi) {
>> "%PS_AILAN%" echo   $baseUrl = 'http://' + $ep.IP + ':' + $ep.Port; $info = 'Service Active'
>> "%PS_AILAN%" echo   if ($ep.Kind -eq 'OLLAMA') {
>> "%PS_AILAN%" echo     try {
>> "%PS_AILAN%" echo       $ps = Invoke-RestMethod -Uri ($baseUrl + '/api/ps') -Method Get -TimeoutSec 2 -ErrorAction Stop
>> "%PS_AILAN%" echo       if ($ps.models -and @($ps.models).Count -gt 0) { $info = 'Loaded: ' + ((@($ps.models) ^| ForEach-Object { $_.name }) -join ', ') }
>> "%PS_AILAN%" echo       else {
>> "%PS_AILAN%" echo         $tg = Invoke-RestMethod -Uri ($baseUrl + '/api/tags') -Method Get -TimeoutSec 2 -ErrorAction Stop
>> "%PS_AILAN%" echo         if ($tg.models -and @($tg.models).Count -gt 0) { $info = 'Installed: ' + ((@($tg.models) ^| Select-Object -First 3 ^| ForEach-Object { $_.name }) -join ', ') }
>> "%PS_AILAN%" echo       }
>> "%PS_AILAN%" echo     } catch {}
>> "%PS_AILAN%" echo   } elseif ($ep.Kind -eq 'OAI') {
>> "%PS_AILAN%" echo     try {
>> "%PS_AILAN%" echo       $md = Invoke-RestMethod -Uri ($baseUrl + '/v1/models') -Method Get -TimeoutSec 2 -ErrorAction Stop
>> "%PS_AILAN%" echo       if ($md.data -and @($md.data).Count -gt 0) { $info = 'Models: ' + ((@($md.data) ^| Select-Object -First 3 ^| ForEach-Object { $_.id }) -join ', ') }
>> "%PS_AILAN%" echo     } catch {}
>> "%PS_AILAN%" echo   } elseif ($ep.Kind -eq 'COMFY') {
>> "%PS_AILAN%" echo     try {
>> "%PS_AILAN%" echo       $cs = Invoke-RestMethod -Uri ($baseUrl + '/system_stats') -Method Get -TimeoutSec 2 -ErrorAction Stop
>> "%PS_AILAN%" echo       if ($cs.devices -and @($cs.devices).Count -gt 0) { $info = 'ComfyUI GPU: ' + $cs.devices[0].name }
>> "%PS_AILAN%" echo     } catch {}
>> "%PS_AILAN%" echo   } elseif ($ep.Kind -eq 'SDWEB') {
>> "%PS_AILAN%" echo     try {
>> "%PS_AILAN%" echo       $op = Invoke-RestMethod -Uri ($baseUrl + '/sdapi/v1/options') -Method Get -TimeoutSec 2 -ErrorAction Stop
>> "%PS_AILAN%" echo       if ($op.sd_model_checkpoint) { $info = 'Checkpoint: ' + $op.sd_model_checkpoint }
>> "%PS_AILAN%" echo     } catch {}
>> "%PS_AILAN%" echo   }
>> "%PS_AILAN%" echo   $finalRows.Add([PSCustomObject]@{ IP = $ep.IP; Port = $ep.Port; Ms = ($ep.Ms.ToString() + ' ms'); Svc = $ep.Svc; Info = $info })
>> "%PS_AILAN%" echo }
>> "%PS_AILAN%" echo Update-LanAiPct 100 ('Swept ' + $ips.Count + ' LAN hosts across 10 AI agent ports')
>> "%PS_AILAN%" echo Write-Host ''; Write-Host ''
>> "%PS_AILAN%" echo Write-Host ($cSub + '--- LAN-Wide AI Agent ^& Model Discovery (' + $ips.Count + ' Hosts Scanned) ---' + $cRst)
>> "%PS_AILAN%" echo Write-Host ''
>> "%PS_AILAN%" echo if ($finalRows.Count -eq 0) {
>> "%PS_AILAN%" echo   Write-Host ($cOrg + '[i] No open local/LAN AI model servers found across ' + $ips.Count + ' hosts (Run [3] Network Devices Sweeper first to populate idle LAN hosts).' + $cRst)
>> "%PS_AILAN%" echo } else {
>> "%PS_AILAN%" echo   Write-Host ($cSub + ('{0,-16} {1,-7} {2,-9} {3,-22} {4}' -f 'HostIP','Port','Latency','AI Service','Loaded Models / Info') + $cRst)
>> "%PS_AILAN%" echo   foreach ($fr in ($finalRows ^| Sort-Object IP, Port)) {
>> "%PS_AILAN%" echo     Write-Host ($cCyn + ('{0,-16} ' -f $fr.IP) + $cYel + ('{0,-7} ' -f $fr.Port) + $cGrn + ('{0,-9} ' -f $fr.Ms) + $cPur + ('{0,-22} ' -f $fr.Svc) + $cGrn + $fr.Info + $cRst)
>> "%PS_AILAN%" echo   }
>> "%PS_AILAN%" echo }
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_AILAN%"
if exist "%PS_AILAN%" del /f /q "%PS_AILAN%" >nul 2>&1
set "NOVANET_FAV_FILE="
goto WD_ACTIONS

:: ============================================================================
:: [B] PORT SEARCH, PORT SWEEPER, PORT LISTENER & FIREWALL CONTROL (ADVANCED)
:: ============================================================================
:PORT_SEARCH
cls
echo %C_RED_DARK%=== [B] NovaNET FIREWALL ^& PORT CONFIGURATION CONSOLE ===%C_RESET%
echo.
call :DOT_ANIM "Scanning active listening ports" 2
echo %C_SUBHDR%--- Active Listening / Open Ports on This Device ---%C_RESET%
echo.
set "PS_PORT=%TEMP%\novanet_port_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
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
>> "%PS_PORT%" echo $fwRules = @(@(Get-NetFirewallRule -Name 'NovaNET_Open_*' -ErrorAction SilentlyContinue) + @(Get-NetFirewallRule -Name 'NovaNET_Closed_*' -ErrorAction SilentlyContinue) + @(Get-NetFirewallRule -DisplayName 'NovaNET_Open_*' -ErrorAction SilentlyContinue) + @(Get-NetFirewallRule -DisplayName 'NovaNET_Closed_*' -ErrorAction SilentlyContinue) ^| Sort-Object Name -Unique)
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
>> "%PS_PORT%" echo $procCache = @{}
>> "%PS_PORT%" echo foreach ($r in (@($mistConns + $otherConns))) {
>> "%PS_PORT%" echo   $pInt = [int]$r.LocalPort
>> "%PS_PORT%" echo   $seenPorts[$pInt] = $true
>> "%PS_PORT%" echo   $isMist = $mistPorts.ContainsKey($pInt)
>> "%PS_PORT%" echo   $procName = 'N/A'
>> "%PS_PORT%" echo   if ($isMist) { $procName = 'NovaNET Firewall Config' }
>> "%PS_PORT%" echo   else {
>> "%PS_PORT%" echo     $ownPid = [int]$r.OwningProcess
>> "%PS_PORT%" echo     if ($procCache.ContainsKey($ownPid)) { $procName = $procCache[$ownPid] }
>> "%PS_PORT%" echo     else { try { $pObj = Get-Process -Id $ownPid -ErrorAction SilentlyContinue; if ($pObj) { $procName = $pObj.ProcessName } } catch {}; $procCache[$ownPid] = $procName }
>> "%PS_PORT%" echo   }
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
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_PORT%"
if exist "%PS_PORT%" del /f /q "%PS_PORT%" >nul 2>&1

:PORT_ACTIONS_MENU
echo.
echo %C_SUBHDR%--- Firewall Actions ---%C_RESET%
echo.
echo %C_SUBHDR%[S] %C_PURPLE%Port Sweeper (Async TCP port scan on local/remote IP or host)%C_RESET%
echo %C_SUBHDR%[L] %C_PURPLE%Port Listener (Bind local TCP/UDP port ^& log incoming probes)%C_RESET%
echo %C_SUBHDR%[O] %C_PURPLE%Open a port in Windows Firewall (Inbound TCP/UDP)%C_RESET%
echo %C_SUBHDR%[C] %C_PURPLE%Close/block a port in Windows Firewall (Inbound TCP/UDP)%C_RESET%
echo %C_SUBHDR%[D] %C_PURPLE%Delete NovaNET Firewall Rule(s)%C_RESET%
echo %C_SUBHDR%[R] %C_PURPLE%Refresh open ports list%C_RESET%
echo %C_PINK%[B] Back to main menu%C_RESET%
echo.

:PORT_PROMPT
<nul set /p "=%C_INPUT%Press [S/L/O/C/D/R/B]: "
choice /c SLOCDRB /n >nul
set "P_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%P_RC%"=="7" goto MENU
if "%P_RC%"=="6" goto PORT_SEARCH
if "%P_RC%"=="5" goto PORT_DELETE
if "%P_RC%"=="4" goto PORT_CLOSE
if "%P_RC%"=="3" goto PORT_OPEN
if "%P_RC%"=="2" goto PORT_LISTEN
if "%P_RC%"=="1" goto PORT_SWEEP
goto PORT_PROMPT

:PORT_LISTEN
echo.
echo.
echo %C_SUBHDR%--- Interactive Port Listener (TCP / UDP) ---%C_RESET%
echo.
:PORT_LISTEN_NUM
<nul set /p "=%C_INPUT%Enter port number to listen on (default 4444, 1-65535, or B to cancel): "
set "L_PORT="
set /p "L_PORT="
<nul set /p "=%C_RESET%"
if defined L_PORT set "L_PORT=!L_PORT:"=!"
if /I "!L_PORT!"=="B" goto PORT_ACTIONS_MENU
if "!L_PORT!"=="" set "L_PORT=4444"

call :VALIDATE_PORT "!L_PORT!" L_PORT
if errorlevel 1 (
  call :PRINT_ERR "Invalid port. Enter an integer between 1 and 65535 (or B to cancel)."
  goto PORT_LISTEN_NUM
)

<nul set /p "=%C_INPUT%Protocol - Press [T] TCP, [U] UDP, or [B] Cancel: "
choice /c TUB /n >nul
set "LPR_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%LPR_RC%"=="3" goto PORT_ACTIONS_MENU
if "%LPR_RC%"=="2" (set "L_PROTO=UDP") else (set "L_PROTO=TCP")

echo.
<nul set /p "=%C_INPUT%Add temporary inbound Windows Firewall rule while listening? [Y/N/B]: "
choice /c YNB /n >nul
set "LFW_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%LFW_RC%"=="3" goto PORT_ACTIONS_MENU
if "%LFW_RC%"=="1" (set "L_TEMP_FW=1") else (set "L_TEMP_FW=0")

set "NOVANET_L_PORT=!L_PORT!"
set "NOVANET_L_PROTO=!L_PROTO!"
set "NOVANET_L_FW=!L_TEMP_FW!"
echo.
echo.

set "PS_PLISTEN=%TEMP%\novanet_plisten_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_PLISTEN%" echo $cHdr = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cPink = '%C_PINK%'; $cRst = '%C_RESET%'
>> "%PS_PLISTEN%" echo function Read-ConsoleNavKey {
>> "%PS_PLISTEN%" echo   $lastKey = $null
>> "%PS_PLISTEN%" echo   while ([Console]::KeyAvailable) { $lastKey = [Console]::ReadKey($true) }
>> "%PS_PLISTEN%" echo   if ($null -eq $lastKey) { return '' }
>> "%PS_PLISTEN%" echo   if ($lastKey.Key -eq [ConsoleKey]::Escape) { return 'ESC' }
>> "%PS_PLISTEN%" echo   return $lastKey.KeyChar.ToString().ToUpper()
>> "%PS_PLISTEN%" echo }
>> "%PS_PLISTEN%" echo $port = [int]("$env:NOVANET_L_PORT".Trim())
>> "%PS_PLISTEN%" echo $proto = "$env:NOVANET_L_PROTO".Trim().ToUpper()
>> "%PS_PLISTEN%" echo $tempFw = ("$env:NOVANET_L_FW".Trim() -eq '1')
>> "%PS_PLISTEN%" echo $fwRuleName = "NovaNET_Temp_Listen_${proto}_${port}"
>> "%PS_PLISTEN%" echo $tcpListener = $null; $udpClient = $null
>> "%PS_PLISTEN%" echo try {
>> "%PS_PLISTEN%" echo   if ($tempFw) {
>> "%PS_PLISTEN%" echo     netsh advfirewall firewall delete rule name="$fwRuleName" ^| Out-Null
>> "%PS_PLISTEN%" echo     netsh advfirewall firewall add rule name="$fwRuleName" dir=in action=allow protocol=$proto localport=$port ^| Out-Null
>> "%PS_PLISTEN%" echo     if ($LASTEXITCODE -eq 0) { Write-Host ($cGrn + '[+] Temporary Firewall Rule Added: ' + $fwRuleName + $cRst) }
>> "%PS_PLISTEN%" echo     else { Write-Host ($cOrg + '[!] Warning: Could not add temporary firewall rule (check Admin).' + $cRst) }
>> "%PS_PLISTEN%" echo   }
>> "%PS_PLISTEN%" echo   if ($proto -eq 'TCP') {
>> "%PS_PLISTEN%" echo     $tcpListener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Any, $port)
>> "%PS_PLISTEN%" echo     $tcpListener.Start()
>> "%PS_PLISTEN%" echo   } else {
>> "%PS_PLISTEN%" echo     $udpClient = New-Object System.Net.Sockets.UdpClient($port)
>> "%PS_PLISTEN%" echo   }
>> "%PS_PLISTEN%" echo   Write-Host ($cHdr + '[*] Listening on 0.0.0.0:' + $port + ' (' + $proto + ')...' + $cRst)
>> "%PS_PLISTEN%" echo   Write-Host ($cPink + '[*] Press [Q], [B], or [Esc] to stop listening and clean up.' + $cRst)
>> "%PS_PLISTEN%" echo   Write-Host ''
>> "%PS_PLISTEN%" echo   $connCount = 0
>> "%PS_PLISTEN%" echo   if ($proto -eq 'TCP') {
>> "%PS_PLISTEN%" echo     $acceptTask = $tcpListener.AcceptTcpClientAsync()
>> "%PS_PLISTEN%" echo     while ($true) {
>> "%PS_PLISTEN%" echo       $k = Read-ConsoleNavKey
>> "%PS_PLISTEN%" echo       if ($k -in @('Q','B','ESC')) { break }
>> "%PS_PLISTEN%" echo       if ($acceptTask.IsCompleted) {
>> "%PS_PLISTEN%" echo         try {
>> "%PS_PLISTEN%" echo           $client = $acceptTask.Result
>> "%PS_PLISTEN%" echo           $connCount++
>> "%PS_PLISTEN%" echo           $ts = Get-Date -Format 'HH:mm:ss'
>> "%PS_PLISTEN%" echo           $remoteEp = $client.Client.RemoteEndPoint.ToString()
>> "%PS_PLISTEN%" echo           Write-Host ($cGrn + '[' + $ts + '] #' + $connCount + ' TCP Connection from ' + $cCyn + $remoteEp + $cRst)
>> "%PS_PLISTEN%" echo           $stream = $client.GetStream()
>> "%PS_PLISTEN%" echo           $stream.ReadTimeout = 500
>> "%PS_PLISTEN%" echo           $buf = New-Object byte[] 2048
>> "%PS_PLISTEN%" echo           $waitSw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_PLISTEN%" echo           while (-not $stream.DataAvailable -and $waitSw.ElapsedMilliseconds -lt 450) { Start-Sleep -Milliseconds 25 }
>> "%PS_PLISTEN%" echo           if ($stream.DataAvailable) {
>> "%PS_PLISTEN%" echo             $read = $stream.Read($buf, 0, $buf.Length)
>> "%PS_PLISTEN%" echo             if ($read -gt 0) {
>> "%PS_PLISTEN%" echo               $txt = [System.Text.Encoding]::ASCII.GetString($buf, 0, $read) -replace '[^\x20-\x7E]', '.'
>> "%PS_PLISTEN%" echo               if ($txt.Length -gt 120) { $txt = $txt.Substring(0, 120) + '...' }
>> "%PS_PLISTEN%" echo               Write-Host ($cPur + '    Payload (' + $read + ' B): ' + $cYel + $txt + $cRst)
>> "%PS_PLISTEN%" echo             }
>> "%PS_PLISTEN%" echo           }
>> "%PS_PLISTEN%" echo           $client.Close()
>> "%PS_PLISTEN%" echo         } catch {}
>> "%PS_PLISTEN%" echo         $acceptTask = $tcpListener.AcceptTcpClientAsync()
>> "%PS_PLISTEN%" echo       }
>> "%PS_PLISTEN%" echo       Start-Sleep -Milliseconds 40
>> "%PS_PLISTEN%" echo     }
>> "%PS_PLISTEN%" echo   } else {
>> "%PS_PLISTEN%" echo     $rxTask = $udpClient.ReceiveAsync()
>> "%PS_PLISTEN%" echo     while ($true) {
>> "%PS_PLISTEN%" echo       $k = Read-ConsoleNavKey
>> "%PS_PLISTEN%" echo       if ($k -in @('Q','B','ESC')) { break }
>> "%PS_PLISTEN%" echo       if ($rxTask.IsCompleted) {
>> "%PS_PLISTEN%" echo         try {
>> "%PS_PLISTEN%" echo           $pkt = $rxTask.Result
>> "%PS_PLISTEN%" echo           $connCount++
>> "%PS_PLISTEN%" echo           $ts = Get-Date -Format 'HH:mm:ss'
>> "%PS_PLISTEN%" echo           $remoteEp = $pkt.RemoteEndPoint.ToString()
>> "%PS_PLISTEN%" echo           $txt = [System.Text.Encoding]::ASCII.GetString($pkt.Buffer) -replace '[^\x20-\x7E]', '.'
>> "%PS_PLISTEN%" echo           if ($txt.Length -gt 120) { $txt = $txt.Substring(0, 120) + '...' }
>> "%PS_PLISTEN%" echo           Write-Host ($cGrn + '[' + $ts + '] #' + $connCount + ' UDP Datagram (' + $pkt.Buffer.Length + ' B) from ' + $cCyn + $remoteEp + $cRst)
>> "%PS_PLISTEN%" echo           if ($pkt.Buffer.Length -gt 0) { Write-Host ($cPur + '    Payload: ' + $cYel + $txt + $cRst) }
>> "%PS_PLISTEN%" echo         } catch {}
>> "%PS_PLISTEN%" echo         $rxTask = $udpClient.ReceiveAsync()
>> "%PS_PLISTEN%" echo       }
>> "%PS_PLISTEN%" echo       Start-Sleep -Milliseconds 40
>> "%PS_PLISTEN%" echo     }
>> "%PS_PLISTEN%" echo   }
>> "%PS_PLISTEN%" echo   Write-Host ''
>> "%PS_PLISTEN%" echo   Write-Host ($cOrg + '[i] Listener stopped. Total probes/connections logged: ' + $connCount + $cRst)
>> "%PS_PLISTEN%" echo } catch {
>> "%PS_PLISTEN%" echo   Write-Host ($cRed + '[!] Failed to bind ' + $proto + ' port ' + $port + ': ' + $_.Exception.Message + $cRst)
>> "%PS_PLISTEN%" echo } finally {
>> "%PS_PLISTEN%" echo   if ($tcpListener) { try { $tcpListener.Stop() } catch {} }
>> "%PS_PLISTEN%" echo   if ($udpClient) { try { $udpClient.Close() } catch {} }
>> "%PS_PLISTEN%" echo   if ($tempFw) {
>> "%PS_PLISTEN%" echo     netsh advfirewall firewall delete rule name="$fwRuleName" ^| Out-Null
>> "%PS_PLISTEN%" echo     Write-Host ($cPur + '[-] Temporary Firewall Rule Removed: ' + $fwRuleName + $cRst)
>> "%PS_PLISTEN%" echo   }
>> "%PS_PLISTEN%" echo }
endlocal

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_PLISTEN%"
if exist "%PS_PLISTEN%" del /f /q "%PS_PLISTEN%" >nul 2>&1
set "NOVANET_L_PORT="
set "NOVANET_L_PROTO="
set "NOVANET_L_FW="
goto PORT_ACTIONS_MENU

:PORT_SWEEP
echo.
echo.
echo %C_SUBHDR%--- Async TCP Port Sweeper ---%C_RESET%
echo.
:PORT_SWEEP_TARGET
call :PROMPT_TARGET "Sweep Target" "127.0.0.1" SW_TARGET
if errorlevel 1 goto PORT_ACTIONS_MENU

echo.
echo %C_SUBHDR%[1] %C_PURPLE%Quick Service Sweep (31 common + AI ports + closed/open status)%C_RESET%
echo %C_SUBHDR%[2] %C_PURPLE%Custom Port Range   (e.g. 1-1024, max 2000 ports per sweep)%C_RESET%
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
setlocal DisableDelayedExpansion
> "%PS_SWEEP%" echo $esc = '%ESC%'; $cHdr = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cRst = '%C_RESET%'
>> "%PS_SWEEP%" echo $target = "$env:NOVANET_SW_TARGET".Trim()
>> "%PS_SWEEP%" echo $mode = "$env:NOVANET_SW_MODE".Trim()
>> "%PS_SWEEP%" echo $rangeRaw = "$env:NOVANET_SW_RANGE".Trim()
>> "%PS_SWEEP%" echo $svcMap = @{ 21='FTP'; 22='SSH'; 23='Telnet'; 25='SMTP'; 53='DNS'; 80='HTTP'; 110='POP3'; 135='MS-RPC'; 139='NetBIOS'; 143='IMAP'; 443='HTTPS'; 445='SMB'; 587='SMTP-TLS'; 993='IMAPS'; 995='POP3S'; 1234='LM Studio'; 1433='MSSQL'; 3000='Open WebUI'; 3306='MySQL'; 3389='RDP'; 5000='HALO/Flask'; 5432='PostgreSQL'; 5900='VNC'; 7860='Forge/A1111'; 8000='vLLM'; 8080='HTTP-Alt/llama'; 8188='ComfyUI (Flux)'; 8443='HTTPS-Alt'; 9931='llama-server'; 11434='Ollama'; 25565='Minecraft'; 27015='Steam/Source'; 27017='MongoDB' }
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
>> "%PS_SWEEP%" echo   $batchSw = [System.Diagnostics.Stopwatch]::StartNew()
>> "%PS_SWEEP%" echo   while ($batchSw.ElapsedMilliseconds -lt 250) {
>> "%PS_SWEEP%" echo     $anyPending = $false
>> "%PS_SWEEP%" echo     foreach ($t in $tasks) { if (-not $t.Handle.IsCompleted) { $anyPending = $true; break } }
>> "%PS_SWEEP%" echo     if (-not $anyPending) { break }
>> "%PS_SWEEP%" echo     Start-Sleep -Milliseconds 15
>> "%PS_SWEEP%" echo   }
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
endlocal

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SWEEP%"
set "SWEEP_RC=%ERRORLEVEL%"
if exist "%PS_SWEEP%" del /f /q "%PS_SWEEP%" >nul 2>&1
set "NOVANET_SW_TARGET="
set "NOVANET_SW_MODE="
set "NOVANET_SW_RANGE="

if "%SWEEP_RC%"=="2" (
  call :PRINT_ERR "Invalid range. Use START-END between 1 and 65535 (max 2000 ports)."
  goto PORT_SWEEP_RANGE
)
if "%SWEEP_RC%"=="3" (
  call :PRINT_ERR "Could not resolve target IP/hostname. Please enter a valid address."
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

call :VALIDATE_PORT "!P_NUM!" P_NUM
if errorlevel 1 (
  call :PRINT_ERR "Invalid port. Enter an integer between 1 and 65535 (or B to cancel)."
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
setlocal DisableDelayedExpansion
> "%PS_POPEN%" echo $ErrorActionPreference = 'Stop'
>> "%PS_POPEN%" echo $num = "$env:NOVANET_PORT_NUM".Trim()
>> "%PS_POPEN%" echo $proto = "$env:NOVANET_PORT_PROTO".Trim()
>> "%PS_POPEN%" echo $rOpen = "NovaNET_Open_${proto}_${num}"
>> "%PS_POPEN%" echo $rClosed = "NovaNET_Closed_${proto}_${num}"
>> "%PS_POPEN%" echo netsh advfirewall firewall delete rule name="$rClosed" ^| Out-Null
>> "%PS_POPEN%" echo netsh advfirewall firewall delete rule name="$rOpen" ^| Out-Null
>> "%PS_POPEN%" echo netsh advfirewall firewall add rule name="$rOpen" dir=in action=allow protocol=$proto localport=$num ^| Out-Null
>> "%PS_POPEN%" echo if ($LASTEXITCODE -ne 0) { exit 1 }
endlocal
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

call :VALIDATE_PORT "!P_NUM!" P_NUM
if errorlevel 1 (
  call :PRINT_ERR "Invalid port. Enter an integer between 1 and 65535 (or B to cancel)."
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
setlocal DisableDelayedExpansion
> "%PS_PCLOSE%" echo $num = "$env:NOVANET_PORT_NUM".Trim()
>> "%PS_PCLOSE%" echo $proto = "$env:NOVANET_PORT_PROTO".Trim()
>> "%PS_PCLOSE%" echo $rOpen = "NovaNET_Open_${proto}_${num}"
>> "%PS_PCLOSE%" echo $rClosed = "NovaNET_Closed_${proto}_${num}"
>> "%PS_PCLOSE%" echo netsh advfirewall firewall delete rule name="$rOpen" ^| Out-Null
>> "%PS_PCLOSE%" echo netsh advfirewall firewall delete rule protocol=$proto localport=$num ^| Out-Null
>> "%PS_PCLOSE%" echo netsh advfirewall firewall add rule name="$rClosed" dir=in action=block protocol=$proto localport=$num ^| Out-Null
>> "%PS_PCLOSE%" echo if ($LASTEXITCODE -ne 0) { exit 1 }
endlocal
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
setlocal DisableDelayedExpansion
> "%PS_PLIST%" echo $cHdr = '%C_SUBHDR%'; $cBody = '%C_PURPLE%'; $cDarkRed = '%C_RED_DARK%'; $cGrn = '%C_GREEN%'; $cRed = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cRst = '%C_RESET%'
>> "%PS_PLIST%" echo $rules = @(@(Get-NetFirewallRule -Name 'NovaNET_Open_*' -ErrorAction SilentlyContinue) + @(Get-NetFirewallRule -Name 'NovaNET_Closed_*' -ErrorAction SilentlyContinue) + @(Get-NetFirewallRule -DisplayName 'NovaNET_Open_*' -ErrorAction SilentlyContinue) + @(Get-NetFirewallRule -DisplayName 'NovaNET_Closed_*' -ErrorAction SilentlyContinue) ^| Sort-Object Name -Unique ^| Sort-Object DisplayName)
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
endlocal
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
  call :PRINT_ERR "Input cannot be empty. Enter a rule ID, A, or B."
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
setlocal DisableDelayedExpansion
> "%PS_PDEL%" echo $ErrorActionPreference = 'Stop'
>> "%PS_PDEL%" echo $raw = "$env:NOVANET_PDEL_IN".Trim()
>> "%PS_PDEL%" echo $rules = @(@(Get-NetFirewallRule -Name 'NovaNET_Open_*' -ErrorAction SilentlyContinue) + @(Get-NetFirewallRule -Name 'NovaNET_Closed_*' -ErrorAction SilentlyContinue) + @(Get-NetFirewallRule -DisplayName 'NovaNET_Open_*' -ErrorAction SilentlyContinue) + @(Get-NetFirewallRule -DisplayName 'NovaNET_Closed_*' -ErrorAction SilentlyContinue) ^| Sort-Object Name -Unique ^| Sort-Object DisplayName)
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
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_PDEL%" >nul 2>&1
set "PDEL_RC=%ERRORLEVEL%"
if exist "%PS_PDEL%" del /f /q "%PS_PDEL%" >nul 2>&1
set "NOVANET_PDEL_IN="

if "%PDEL_RC%"=="2" (
  <nul set /p "=%ESC%[2K%ESC%[1G"
  call :PRINT_ERR "Invalid rule ID. Enter a valid number from the list, A, or B."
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
:: [C] RESTORE POINTS & ROLLBACK SYSTEM (ADVANCED)
:: ============================================================================
:RESTORE_POINTS
cls
echo %C_RED_DARK%=== [C] NovaNET BACKUPS ^& SYSTEM RESTORATION ===%C_RESET%
echo %C_PURPLE%Backup Vault: %BACKUP_DIR%%C_RESET%
echo.
echo %C_SUBHDR%--- Saved NovaNET Restore Points (With Timestamps) ---%C_RESET%
echo.
set "NOVANET_BACKUP_DIR=%BACKUP_DIR%"
set "PS_RP_LIST=%TEMP%\novanet_rplist_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_RP_LIST%" echo $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGry = '%C_DARK_GREY%'; $cRst = '%C_RESET%'
>> "%PS_RP_LIST%" echo $dir = "$env:NOVANET_BACKUP_DIR"
>> "%PS_RP_LIST%" echo $folders = Get-ChildItem -LiteralPath $dir -Directory -Filter 'RP_*' -ErrorAction SilentlyContinue ^| Sort-Object Name -Descending
>> "%PS_RP_LIST%" echo if (-not $folders) { Write-Host ($cPur + 'No NovaNET restore points found yet' + $cRst) } else {
>> "%PS_RP_LIST%" echo   $idx = 1; foreach ($f in $folders) {
>> "%PS_RP_LIST%" echo     $metaFile = Join-Path -Path $f.FullName -ChildPath 'meta.json'; $ts = $null; $lbl = 'Snapshot'
>> "%PS_RP_LIST%" echo     if (Test-Path -LiteralPath $metaFile) { try { $m = Get-Content -LiteralPath $metaFile -Raw ^| ConvertFrom-Json; $ts = $m.Timestamp; if ($m.Label) { $lbl = $m.Label } } catch {} }
>> "%PS_RP_LIST%" echo     if (-not $ts -and $f.Name -match '^^RP_(\d{4})(\d{2})(\d{2})_(\d{2})(\d{2})(\d{2})$') { $ts = ($matches[1] + '-' + $matches[2] + '-' + $matches[3] + ' ' + $matches[4] + ':' + $matches[5] + ':' + $matches[6]) }
>> "%PS_RP_LIST%" echo     if (-not $ts) { $ts = $f.CreationTime.ToString('yyyy-MM-dd HH:mm:ss') }
>> "%PS_RP_LIST%" echo     Write-Host ($cSub + '  [' + $idx + '] ' + $cPur + $ts + $cSub + '  ^|  ' + $cCyn + $lbl + $cGry + '  (' + $f.Name + ')' + $cRst); $idx++
>> "%PS_RP_LIST%" echo   }
>> "%PS_RP_LIST%" echo }
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_RP_LIST%"
if exist "%PS_RP_LIST%" del /f /q "%PS_RP_LIST%" >nul 2>&1
set "NOVANET_BACKUP_DIR="

echo.
echo %C_SUBHDR%--- Restore Point Actions ---%C_RESET%
echo.
echo %C_SUBHDR%[C] %C_PURPLE%Create a new NovaNET Restore Point (Firewall + IP/DNS State)%C_RESET%
echo %C_SUBHDR%[R] %C_PURPLE%Rollback / Restore from a saved Restore Point%C_RESET%
echo %C_SUBHDR%[W] %C_PURPLE%Create a Windows OS System Restore Point (Requires Admin)%C_RESET%
echo %C_SUBHDR%[D] %C_PURPLE%Delete a saved Restore Point%C_RESET%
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
  call :PRINT_ERR "Input cannot be empty. Enter a valid ID or folder name (or B to cancel)."
  goto RP_RB_PROMPT
)
set "NOVANET_RP_ID=!RP_ID!"
set "NOVANET_BACKUP_DIR=%BACKUP_DIR%"
echo.
call :DOT_ANIM "Rolling back firewall and network settings" 2 "no_done"
set "PS_RP_RB=%TEMP%\novanet_rprb_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_RP_RB%" echo $ErrorActionPreference = 'Stop'
>> "%PS_RP_RB%" echo $dir = "$env:NOVANET_BACKUP_DIR"; $raw = "$env:NOVANET_RP_ID".Trim(); $folders = @(Get-ChildItem -LiteralPath $dir -Directory -Filter 'RP_*' -ErrorAction SilentlyContinue ^| Sort-Object Name -Descending)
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
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_RP_RB%" >nul 2>&1
set "RB_RC=%ERRORLEVEL%"
if exist "%PS_RP_RB%" del /f /q "%PS_RP_RB%" >nul 2>&1
set "NOVANET_RP_ID="
set "NOVANET_BACKUP_DIR="

if "%RB_RC%"=="2" (
  <nul set /p "=%ESC%[2K%ESC%[1G"
  call :PRINT_ERR "Restore point not found. Enter a valid ID or folder name (or B to cancel)."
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
setlocal DisableDelayedExpansion
> "%PS_WIN_RP%" echo $ErrorActionPreference = 'Stop'
>> "%PS_WIN_RP%" echo $desc = "$env:NOVANET_WIN_RP_DESC"
>> "%PS_WIN_RP%" echo $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
>> "%PS_WIN_RP%" echo if (-not $isAdmin) { exit 1 }
>> "%PS_WIN_RP%" echo Enable-ComputerRestore -Drive ($env:SystemDrive + '\') -ErrorAction SilentlyContinue
>> "%PS_WIN_RP%" echo Checkpoint-Computer -Description $desc -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop
endlocal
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
  call :PRINT_ERR "Input cannot be empty. Enter a valid ID or folder name (or B to cancel)."
  goto RP_DEL_PROMPT
)
set "NOVANET_DEL_ID=!DEL_ID!"
set "NOVANET_BACKUP_DIR=%BACKUP_DIR%"
echo.
call :DOT_ANIM "Deleting restore point" 1 "no_done"
set "PS_DEL=%TEMP%\novanet_del_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_DEL%" echo $ErrorActionPreference = 'Stop'
>> "%PS_DEL%" echo $dir = "$env:NOVANET_BACKUP_DIR"; $raw = "$env:NOVANET_DEL_ID".Trim(); $folders = @(Get-ChildItem -LiteralPath $dir -Directory -Filter 'RP_*' -ErrorAction SilentlyContinue ^| Sort-Object Name -Descending)
>> "%PS_DEL%" echo $target = $null
>> "%PS_DEL%" echo if ($raw -match '^\d+$') { $idx = [int]$raw; if ($idx -ge 1 -and $idx -le $folders.Count) { $target = $folders[$idx - 1] } }
>> "%PS_DEL%" echo if (-not $target) { $target = $folders ^| Where-Object { $_.Name -ieq $raw } ^| Select-Object -First 1 }
>> "%PS_DEL%" echo if (-not $target) { exit 2 }
>> "%PS_DEL%" echo Remove-Item -LiteralPath $target.FullName -Recurse -Force
endlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_DEL%" >nul 2>&1
set "DEL_RC=%ERRORLEVEL%"
if exist "%PS_DEL%" del /f /q "%PS_DEL%" >nul 2>&1
set "NOVANET_DEL_ID="
set "NOVANET_BACKUP_DIR="

if "%DEL_RC%"=="2" (
  <nul set /p "=%ESC%[2K%ESC%[1G"
  call :PRINT_ERR "Restore point not found. Enter a valid ID or folder name (or B to cancel)."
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

:: ============================================================================
:: [D] RAW IPv4 PACKET SNIFFER & HEADER INSPECTOR (ADVANCED - NO NPCAP NEEDED)
:: ============================================================================
:PACKET_SNIFFER
cls
echo %C_RED_DARK%=== [D] NovaNET RAW IPv4 PACKET SNIFFER ^& HEADER INSPECTOR ===%C_RESET%
echo.

set "PS_SNIF_SEL=%TEMP%\novanet_snifsel_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_SNIF_SEL%" echo $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cRst = '%C_RESET%'
>> "%PS_SNIF_SEL%" echo $r = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Sort-Object RouteMetric ^| Select-Object -First 1
>> "%PS_SNIF_SEL%" echo $defIdx = if ($r) { $r.InterfaceIndex } else { -1 }
>> "%PS_SNIF_SEL%" echo $nics = @(Get-NetAdapter -ErrorAction SilentlyContinue ^| Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -notlike '*Loopback*' })
>> "%PS_SNIF_SEL%" echo $items = New-Object System.Collections.Generic.List[object]
>> "%PS_SNIF_SEL%" echo foreach ($n in $nics) {
>> "%PS_SNIF_SEL%" echo   $ip = (Get-NetIPAddress -InterfaceIndex $n.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue ^| Where-Object { $_.IPAddress -notlike '169.254.*' } ^| Select-Object -First 1).IPAddress
>> "%PS_SNIF_SEL%" echo   if ($ip) { $items.Add([PSCustomObject]@{ Name = $n.Name; IP = $ip; IsDef = ($n.ifIndex -eq $defIdx) }) }
>> "%PS_SNIF_SEL%" echo }
>> "%PS_SNIF_SEL%" echo if ($items.Count -eq 0) { exit 2 }
>> "%PS_SNIF_SEL%" echo elseif ($items.Count -eq 1) {
>> "%PS_SNIF_SEL%" echo   Write-Host ($cPur + 'Capturing on active interface: ' + $cCyn + $items[0].Name + ' (' + $items[0].IP + ')' + $cRst)
>> "%PS_SNIF_SEL%" echo   exit 1
>> "%PS_SNIF_SEL%" echo } else {
>> "%PS_SNIF_SEL%" echo   Write-Host ($cSub + '--- Select Capture Interface ---' + $cRst)
>> "%PS_SNIF_SEL%" echo   Write-Host ''
>> "%PS_SNIF_SEL%" echo   for ($i = 0; $i -lt $items.Count; $i++) {
>> "%PS_SNIF_SEL%" echo     $tag = if ($items[$i].IsDef) { ' ' + $cGrn + '[Default Route]' + $cRst } else { '' }
>> "%PS_SNIF_SEL%" echo     Write-Host ($cSub + '[' + ($i + 1) + '] ' + $cCyn + $items[$i].Name + $cPur + ' (' + $items[$i].IP + ')' + $tag + $cRst)
>> "%PS_SNIF_SEL%" echo   }
>> "%PS_SNIF_SEL%" echo   exit 3
>> "%PS_SNIF_SEL%" echo }
endlocal

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SNIF_SEL%"
set "SNIF_SEL_RC=%ERRORLEVEL%"
if exist "%PS_SNIF_SEL%" del /f /q "%PS_SNIF_SEL%" >nul 2>&1

if "%SNIF_SEL_RC%"=="2" (
  echo.
  call :PRINT_ERR "No active IPv4 interface found to bind raw capture socket."
  echo.
  echo %C_PINK%Press any key to return to Main Menu...%C_RESET%
  pause >nul
  goto MENU
)

set "SNIF_NIC_CHOICE="
if "%SNIF_SEL_RC%"=="1" set "SNIF_NIC_CHOICE=1"
if "%SNIF_SEL_RC%"=="3" (
  echo.
  <nul set /p "=%C_INPUT%Select interface number (or Enter for default): "
  set /p "SNIF_NIC_CHOICE="
  <nul set /p "=%C_RESET%"
)

echo.
<nul set /p "=%C_INPUT%Protocol filter - Press [A] ALL, [T] TCP, [U] UDP, [I] ICMP, or [B] Cancel: "
choice /c ATUIB /n >nul
set "SNIF_PR_RC=%ERRORLEVEL%"
<nul set /p "=%C_RESET%"
if "%SNIF_PR_RC%"=="5" goto MENU
set "SNIF_PROTO=ALL"
if "%SNIF_PR_RC%"=="2" set "SNIF_PROTO=TCP"
if "%SNIF_PR_RC%"=="3" set "SNIF_PROTO=UDP"
if "%SNIF_PR_RC%"=="4" set "SNIF_PROTO=ICMP"

echo.
<nul set /p "=%C_INPUT%Filter by IP or Port (optional, Enter for all traffic, or B to cancel): "
set "SNIF_HOST="
set /p "SNIF_HOST="
<nul set /p "=%C_RESET%"
if defined SNIF_HOST set "SNIF_HOST=!SNIF_HOST:"=!"
if /I "!SNIF_HOST!"=="B" goto MENU

set "NOVANET_SNIF_NIC=!SNIF_NIC_CHOICE!"
set "NOVANET_SNIF_PROTO=!SNIF_PROTO!"
set "NOVANET_SNIF_HOST=!SNIF_HOST!"
set "NOVANET_BACKUP_DIR=%BACKUP_DIR%"
set "NOVANET_FAV_FILE=%FAV_FILE%"
echo.
echo.
call :DOT_ANIM "Binding promiscuous raw IPv4 socket (SIO_RCVALL)" 1 "no_done"

set "PS_SNIF=%TEMP%\novanet_snif_%RANDOM%.ps1"
setlocal DisableDelayedExpansion
> "%PS_SNIF%" echo $esc = '%ESC%'; $cHdr = '%C_RED_DARK%'; $cSub = '%C_SUBHDR%'; $cPur = '%C_PURPLE%'; $cCyn = '%C_CYAN%'; $cGrn = '%C_GREEN%'; $cOrg = '%C_ORANGE%'; $cRed = '%C_RED_BRIGHT%'; $cYel = '%C_YELLOW%'; $cPink = '%C_PINK%'; $cRst = '%C_RESET%'
>> "%PS_SNIF%" echo function Read-ConsoleNavKey {
>> "%PS_SNIF%" echo   $lastKey = $null
>> "%PS_SNIF%" echo   while ([Console]::KeyAvailable) { $lastKey = [Console]::ReadKey($true) }
>> "%PS_SNIF%" echo   if ($null -eq $lastKey) { return '' }
>> "%PS_SNIF%" echo   if ($lastKey.Key -eq [ConsoleKey]::Escape) { return 'ESC' }
>> "%PS_SNIF%" echo   return $lastKey.KeyChar.ToString().ToUpper()
>> "%PS_SNIF%" echo }
>> "%PS_SNIF%" echo $choiceRaw = "$env:NOVANET_SNIF_NIC".Trim()
>> "%PS_SNIF%" echo $protoFilter = "$env:NOVANET_SNIF_PROTO".Trim().ToUpper()
>> "%PS_SNIF%" echo $hostFilter = "$env:NOVANET_SNIF_HOST".Trim()
>> "%PS_SNIF%" echo $backupDir = "$env:NOVANET_BACKUP_DIR"
>> "%PS_SNIF%" echo $favFile = "$env:NOVANET_FAV_FILE"
>> "%PS_SNIF%" echo $r = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue ^| Sort-Object RouteMetric ^| Select-Object -First 1
>> "%PS_SNIF%" echo $defIdx = if ($r) { $r.InterfaceIndex } else { -1 }
>> "%PS_SNIF%" echo $nics = @(Get-NetAdapter -ErrorAction SilentlyContinue ^| Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -notlike '*Loopback*' })
>> "%PS_SNIF%" echo $items = New-Object System.Collections.Generic.List[object]
>> "%PS_SNIF%" echo foreach ($n in $nics) {
>> "%PS_SNIF%" echo   $ip = (Get-NetIPAddress -InterfaceIndex $n.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue ^| Where-Object { $_.IPAddress -notlike '169.254.*' } ^| Select-Object -First 1).IPAddress
>> "%PS_SNIF%" echo   if ($ip) { $items.Add([PSCustomObject]@{ Name = $n.Name; IP = $ip; IsDef = ($n.ifIndex -eq $defIdx) }) }
>> "%PS_SNIF%" echo }
>> "%PS_SNIF%" echo $sel = $null
>> "%PS_SNIF%" echo if ($choiceRaw -match '^\d+$') { $idx = [int]$choiceRaw - 1; if ($idx -ge 0 -and $idx -lt $items.Count) { $sel = $items[$idx] } }
>> "%PS_SNIF%" echo if (-not $sel) { $sel = $items ^| Where-Object { $_.IsDef } ^| Select-Object -First 1 }
>> "%PS_SNIF%" echo if (-not $sel -and $items.Count -gt 0) { $sel = $items[0] }
>> "%PS_SNIF%" echo $nameMap = @{ '127.0.0.1' = 'localhost' }
>> "%PS_SNIF%" echo try { foreach ($d in @(Get-DnsClientCache -ErrorAction SilentlyContinue)) { if ($d.Data -and $d.Entry -and -not $nameMap.ContainsKey($d.Data)) { $nameMap[$d.Data] = $d.Entry } } } catch {}
>> "%PS_SNIF%" echo $swCache = Join-Path -Path $env:TEMP -ChildPath 'novanet_lan_hosts.txt'
>> "%PS_SNIF%" echo if (Test-Path -LiteralPath $swCache) {
>> "%PS_SNIF%" echo   foreach ($sl in @(Get-Content -LiteralPath $swCache -ErrorAction SilentlyContinue)) {
>> "%PS_SNIF%" echo     $sp = $sl -split '\^|'
>> "%PS_SNIF%" echo     if ($sp.Count -ge 4 -and $sp[1] -and $sp[3] -and $sp[3] -ne 'Unknown' -and $sp[3] -ne 'Private (Random)') { $nameMap[$sp[1]] = $sp[3] }
>> "%PS_SNIF%" echo   }
>> "%PS_SNIF%" echo }
>> "%PS_SNIF%" echo if ($favFile -and (Test-Path -LiteralPath $favFile)) {
>> "%PS_SNIF%" echo   foreach ($fl in @(Get-Content -LiteralPath $favFile -ErrorAction SilentlyContinue)) {
>> "%PS_SNIF%" echo     $fp = $fl -split '\^|'
>> "%PS_SNIF%" echo     if ($fp.Count -ge 2 -and $fp[0] -and $fp[1] -and $fp[1] -ne '-' -and $fp[1] -ne 'Recent') { $nameMap[$fp[0]] = $fp[1] }
>> "%PS_SNIF%" echo   }
>> "%PS_SNIF%" echo }
>> "%PS_SNIF%" echo if ($sel -and $sel.IP -and $env:COMPUTERNAME) { $nameMap[$sel.IP] = $env:COMPUTERNAME }
>> "%PS_SNIF%" echo function Format-Ep([string]$ip, [int]$port) {
>> "%PS_SNIF%" echo   $known = $nameMap.ContainsKey($ip)
>> "%PS_SNIF%" echo   $hostPart = if ($known) { $nameMap[$ip] } else { $ip }
>> "%PS_SNIF%" echo   $sfx = if ($port -ge 0) { ':' + $port } else { '' }
>> "%PS_SNIF%" echo   $maxHost = 22 - $sfx.Length
>> "%PS_SNIF%" echo   if ($hostPart.Length -gt $maxHost -and $maxHost -gt 3) { $hostPart = $hostPart.Substring(0, $maxHost - 1) + '~' }
>> "%PS_SNIF%" echo   return @{ Text = ($hostPart + $sfx); Known = $known }
>> "%PS_SNIF%" echo }
>> "%PS_SNIF%" echo $sock = $null
>> "%PS_SNIF%" echo try {
>> "%PS_SNIF%" echo   $bindIp = [System.Net.IPAddress]::Parse($sel.IP)
>> "%PS_SNIF%" echo   $sock = New-Object System.Net.Sockets.Socket([System.Net.Sockets.AddressFamily]::InterNetwork, [System.Net.Sockets.SocketType]::Raw, [System.Net.Sockets.ProtocolType]::IP)
>> "%PS_SNIF%" echo   $sock.Bind((New-Object System.Net.IPEndPoint($bindIp, 0)))
>> "%PS_SNIF%" echo   $sock.SetSocketOption([System.Net.Sockets.SocketOptionLevel]::IP, [System.Net.Sockets.SocketOptionName]::HeaderIncluded, $true)
>> "%PS_SNIF%" echo   $inBytes = [byte[]](1, 0, 0, 0); $outBytes = [byte[]](0, 0, 0, 0)
>> "%PS_SNIF%" echo   [void]$sock.IOControl([System.Net.Sockets.IOControlCode]::ReceiveAll, $inBytes, $outBytes)
>> "%PS_SNIF%" echo   $sock.ReceiveTimeout = 200
>> "%PS_SNIF%" echo   [Console]::Write($esc + '[2K' + $esc + '[1G' + $cPur + 'Binding promiscuous raw IPv4 socket (SIO_RCVALL) ' + $cGrn + '[100%%]' + $cRst)
>> "%PS_SNIF%" echo   Start-Sleep -Milliseconds 120
>> "%PS_SNIF%" echo   [Console]::Clear()
>> "%PS_SNIF%" echo   $fLabel = if ($hostFilter) { $protoFilter + ' ^& "' + $hostFilter + '"' } else { $protoFilter }
>> "%PS_SNIF%" echo   Write-Host ($cHdr + '=== [D] NovaNET LIVE PACKET SNIFFER (' + $sel.Name + ' : ' + $sel.IP + ') ===' + $cRst)
>> "%PS_SNIF%" echo   Write-Host ($cSub + 'Filter: ' + $cCyn + $fLabel + $cSub + '   ^|   Controls: [P] ' + $cPur + 'Pause  ' + $cSub + '[C] ' + $cPur + 'Clear  ' + $cSub + '[S] ' + $cPur + 'Save PCAP-TXT  ' + $cPink + '[Q / B] Stop' + $cRst)
>> "%PS_SNIF%" echo   Write-Host ''
>> "%PS_SNIF%" echo   Write-Host ($cSub + ('{0,-10} {1,-7} {2,-22} {3,-22} {4,-7} {5}' -f 'Time','Proto','Source','Destination','Bytes','Flags / Info') + $cRst)
>> "%PS_SNIF%" echo   $buf = New-Object byte[] 65535
>> "%PS_SNIF%" echo   $paused = $false; $capCount = 0; $logLines = New-Object System.Collections.Generic.List[string]
>> "%PS_SNIF%" echo   while ($true) {
>> "%PS_SNIF%" echo     $k = Read-ConsoleNavKey
>> "%PS_SNIF%" echo     if ($k -in @('Q','B','ESC')) { break }
>> "%PS_SNIF%" echo     if ($k -eq 'P') {
>> "%PS_SNIF%" echo       $paused = -not $paused
>> "%PS_SNIF%" echo       Write-Host ($cYel + $(if ($paused) { '[*] Capture PAUSED (press P to resume)' } else { '[*] Capture RESUMED' }) + $cRst)
>> "%PS_SNIF%" echo     }
>> "%PS_SNIF%" echo     if ($k -eq 'C') {
>> "%PS_SNIF%" echo       [Console]::Clear()
>> "%PS_SNIF%" echo       Write-Host ($cHdr + '=== [D] NovaNET LIVE PACKET SNIFFER (' + $sel.Name + ' : ' + $sel.IP + ') ===' + $cRst)
>> "%PS_SNIF%" echo       Write-Host ($cSub + 'Filter: ' + $cCyn + $fLabel + $cSub + '   ^|   Controls: [P] ' + $cPur + 'Pause  ' + $cSub + '[C] ' + $cPur + 'Clear  ' + $cSub + '[S] ' + $cPur + 'Save PCAP-TXT  ' + $cPink + '[Q / B] Stop' + $cRst)
>> "%PS_SNIF%" echo       Write-Host ''
>> "%PS_SNIF%" echo       Write-Host ($cSub + ('{0,-10} {1,-7} {2,-22} {3,-22} {4,-7} {5}' -f 'Time','Proto','Source','Destination','Bytes','Flags / Info') + $cRst)
>> "%PS_SNIF%" echo     }
>> "%PS_SNIF%" echo     if ($k -eq 'S') {
>> "%PS_SNIF%" echo       if (-not (Test-Path -LiteralPath $backupDir)) { New-Item -ItemType Directory -Path $backupDir -Force ^| Out-Null }
>> "%PS_SNIF%" echo       $outFile = Join-Path -Path $backupDir -ChildPath ('Sniff_' + (Get-Date -Format 'yyyyMMdd_HHmmss') + '.txt')
>> "%PS_SNIF%" echo       $logLines ^| Out-File -FilePath $outFile -Encoding UTF8
>> "%PS_SNIF%" echo       Write-Host ($cGrn + '[:D] Saved ' + $logLines.Count + ' packets to ' + $outFile + $cRst)
>> "%PS_SNIF%" echo     }
>> "%PS_SNIF%" echo     if ($paused) { Start-Sleep -Milliseconds 60; continue }
>> "%PS_SNIF%" echo     $len = 0
>> "%PS_SNIF%" echo     try { $len = $sock.Receive($buf) } catch [System.Net.Sockets.SocketException] { continue }
>> "%PS_SNIF%" echo     if ($len -lt 20) { continue }
>> "%PS_SNIF%" echo     $ihl = ($buf[0] -band 0x0F) * 4
>> "%PS_SNIF%" echo     if ($ihl -lt 20 -or $len -lt $ihl) { continue }
>> "%PS_SNIF%" echo     $protoNum = $buf[9]
>> "%PS_SNIF%" echo     $protoName = switch ($protoNum) { 6 { 'TCP' } 17 { 'UDP' } 1 { 'ICMP' } 2 { 'IGMP' } default { 'IP:' + $protoNum } }
>> "%PS_SNIF%" echo     if ($protoFilter -ne 'ALL' -and $protoName -ne $protoFilter) { continue }
>> "%PS_SNIF%" echo     $srcIp = "$($buf[12]).$($buf[13]).$($buf[14]).$($buf[15])"
>> "%PS_SNIF%" echo     $dstIp = "$($buf[16]).$($buf[17]).$($buf[18]).$($buf[19])"
>> "%PS_SNIF%" echo     $sPort = -1; $dPort = -1; $info = 'TTL=' + $buf[8]
>> "%PS_SNIF%" echo     if (($protoNum -eq 6 -or $protoNum -eq 17) -and $len -ge ($ihl + 4)) {
>> "%PS_SNIF%" echo       $sPort = ([int]$buf[$ihl] -shl 8) -bor [int]$buf[$ihl + 1]
>> "%PS_SNIF%" echo       $dPort = ([int]$buf[$ihl + 2] -shl 8) -bor [int]$buf[$ihl + 3]
>> "%PS_SNIF%" echo       if ($protoNum -eq 6 -and $len -ge ($ihl + 14)) {
>> "%PS_SNIF%" echo         $fByte = $buf[$ihl + 13]; $fList = @()
>> "%PS_SNIF%" echo         if ($fByte -band 0x02) { $fList += 'SYN' }
>> "%PS_SNIF%" echo         if ($fByte -band 0x10) { $fList += 'ACK' }
>> "%PS_SNIF%" echo         if ($fByte -band 0x01) { $fList += 'FIN' }
>> "%PS_SNIF%" echo         if ($fByte -band 0x04) { $fList += 'RST' }
>> "%PS_SNIF%" echo         if ($fByte -band 0x08) { $fList += 'PSH' }
>> "%PS_SNIF%" echo         if ($fByte -band 0x20) { $fList += 'URG' }
>> "%PS_SNIF%" echo         $info = if ($fList.Count -gt 0) { '[' + ($fList -join ',') + '] TTL=' + $buf[8] } else { 'TTL=' + $buf[8] }
>> "%PS_SNIF%" echo       }
>> "%PS_SNIF%" echo     } elseif ($protoNum -eq 1 -and $len -ge ($ihl + 2)) {
>> "%PS_SNIF%" echo       $icmpType = switch ($buf[$ihl]) { 8 { 'Echo-Req' } 0 { 'Echo-Reply' } 3 { 'Unreachable' } 11 { 'TTL-Exceeded' } default { 'Type ' + $buf[$ihl] } }
>> "%PS_SNIF%" echo       $info = $icmpType + ' (TTL=' + $buf[8] + ')'
>> "%PS_SNIF%" echo     }
>> "%PS_SNIF%" echo     $srcRaw = if ($sPort -ge 0) { $srcIp + ':' + $sPort } else { $srcIp }
>> "%PS_SNIF%" echo     $dstRaw = if ($dPort -ge 0) { $dstIp + ':' + $dPort } else { $dstIp }
>> "%PS_SNIF%" echo     $srcObj = Format-Ep $srcIp $sPort
>> "%PS_SNIF%" echo     $dstObj = Format-Ep $dstIp $dPort
>> "%PS_SNIF%" echo     $srcDisp = $srcObj.Text; $dstDisp = $dstObj.Text
>> "%PS_SNIF%" echo     if ($hostFilter -and ($srcRaw -notlike "*$hostFilter*") -and ($dstRaw -notlike "*$hostFilter*") -and ($srcDisp -notlike "*$hostFilter*") -and ($dstDisp -notlike "*$hostFilter*")) { continue }
>> "%PS_SNIF%" echo     $capCount++
>> "%PS_SNIF%" echo     $ts = [DateTime]::Now.ToString('HH:mm:ss')
>> "%PS_SNIF%" echo     $pCol = switch ($protoName) { 'TCP' { $cCyn } 'UDP' { $cGrn } 'ICMP' { $cYel } default { $cOrg } }
>> "%PS_SNIF%" echo     $srcCol = if ($srcObj.Known) { $cSub } else { $cPur }
>> "%PS_SNIF%" echo     $dstCol = if ($dstObj.Known) { $cSub } else { $cPur }
>> "%PS_SNIF%" echo     $linePlain = ('{0,-10} {1,-7} {2,-22} {3,-22} {4,-7} {5}' -f $ts, $protoName, $srcDisp, $dstDisp, $len, $info)
>> "%PS_SNIF%" echo     if ($logLines.Count -lt 5000) { $logLines.Add($linePlain) }
>> "%PS_SNIF%" echo     Write-Host ($cPur + ('{0,-10} ' -f $ts) + $pCol + ('{0,-7} ' -f $protoName) + $srcCol + ('{0,-22} ' -f $srcDisp) + $dstCol + ('{0,-22} ' -f $dstDisp) + $cOrg + ('{0,-7} ' -f $len) + $cGrn + $info + $cRst)
>> "%PS_SNIF%" echo   }
>> "%PS_SNIF%" echo   Write-Host ''
>> "%PS_SNIF%" echo   Write-Host ($cOrg + '[i] Sniffer stopped. Total matching packets captured: ' + $capCount + $cRst)
>> "%PS_SNIF%" echo } catch {
>> "%PS_SNIF%" echo   Write-Host ''; Write-Host ($cRed + '[!] Raw Socket Error: ' + $_.Exception.Message + $cRst)
>> "%PS_SNIF%" echo   Write-Host ($cPur + '    Ensure NovaNET is running as Administrator and Windows Firewall allows raw sockets.' + $cRst)
>> "%PS_SNIF%" echo } finally { if ($sock) { try { $sock.Close() } catch {} } }
endlocal

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SNIF%"
if exist "%PS_SNIF%" del /f /q "%PS_SNIF%" >nul 2>&1
set "NOVANET_SNIF_NIC="
set "NOVANET_SNIF_PROTO="
set "NOVANET_SNIF_HOST="
set "NOVANET_BACKUP_DIR="
set "NOVANET_FAV_FILE="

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