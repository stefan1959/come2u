@echo off
setlocal

echo Please be patient while we install and configure RustDesk...
echo.

REM === Ensure C:\Temp exists ===
echo [1/7] Preparing folders...
if not exist C:\Temp mkdir C:\Temp >nul 2>&1

REM === Download latest RustDesk release JSON ===
echo [2/7] Checking latest RustDesk version...
curl -sL "https://api.github.com/repos/rustdesk/rustdesk/releases/latest" -o C:\Temp\latest.json >nul 2>&1
if %errorlevel% neq 0 goto error

REM === Extract ONLY the x86_64.exe URL ===
echo [3/7] Selecting correct RustDesk build...
powershell -NoLogo -NoProfile -Command ^
    "$json = Get-Content 'C:\Temp\latest.json' -Raw | ConvertFrom-Json;" ^
    "$exe = $json.assets | Where-Object { $_.name -like '*x86_64.exe' } | Select-Object -ExpandProperty browser_download_url;" ^
    "Set-Content -Path 'C:\Temp\url.txt' -Value $exe" >nul 2>&1

set /p url=<C:\Temp\url.txt
if "%url%"=="" goto error

REM === Download RustDesk x86_64.exe ===
echo [4/7] Downloading RustDesk...
curl -fSL "%url%" -o C:\Temp\rustdesk.exe >nul 2>&1
if %errorlevel% neq 0 goto error

REM === Kill existing RustDesk instance ===
echo [5/7] Closing any running RustDesk instance...
taskkill /F /IM rustdesk.exe >nul 2>&1

REM === Download config.zip ===
echo [6/7] Downloading configuration...
curl -fSL "https://come2u.com.au/dl/config.zip" -o C:\Temp\config.zip >nul 2>&1
if %errorlevel% neq 0 goto error

REM === Extract config.zip ===
echo [7/7] Applying configuration...
powershell -NoLogo -NoProfile -Command ^
    "Expand-Archive -LiteralPath 'C:\Temp\config.zip' -DestinationPath \"$env:APPDATA\Rustdesk\" -Force" >nul 2>&1
if %errorlevel% neq 0 goto error

set "desktopPath=%USERPROFILE%\OneDrive\Desktop"
if not exist "%desktopPath%" set "desktopPath=%USERPROFILE%\Desktop"

copy /Y C:\Temp\rustdesk.exe "%desktopPath%\Come2u Remote Support.exe" >nul 2>&1
rem copy /Y C:\Temp\rustdesk.exe "%USERPROFILE%\Desktop\Come2u Remote Support.exe" >nul 2>&1

REM === Launch RustDesk ===
start "" C:\Temp\rustdesk.exe

echo.
echo ============================================
echo   Installation completed successfully!
echo   RustDesk has been launched.
echo   This window will close automatically.
echo ============================================
echo.

timeout /t 10 >nul
goto end

:error
echo.
echo ERROR: Something went wrong during the RustDesk installation.
timeout /t 10 >nul

:end
endlocal
exit /b
