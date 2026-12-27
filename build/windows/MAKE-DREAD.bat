@echo off
setlocal
title DREAD
cd /d "%~dp0"
echo.
echo   Joining 7 parts into DREAD-Windows.zip ...
for /L %%i in (1,1,7) do if not exist "DREAD-Windows.zip.00%%i" (
  echo   Missing part: DREAD-Windows.zip.00%%i
  echo   Clone or download the repository again.
  goto fail
)
copy /b "DREAD-Windows.zip.001"+"DREAD-Windows.zip.002"+"DREAD-Windows.zip.003"+"DREAD-Windows.zip.004"+"DREAD-Windows.zip.005"+"DREAD-Windows.zip.006"+"DREAD-Windows.zip.007" "DREAD-Windows.zip" >nul
if errorlevel 1 (
  echo   Could not write the zip. About 2.5 GB of free space is needed.
  goto fail
)
echo   Checking it ...
certutil -hashfile "DREAD-Windows.zip" SHA256 | findstr /i /c:"b4847655170de5675c306459ae371c6c23c43d678c8caecccec9c9df3b482714" >nul
if errorlevel 1 (
  echo   The zip does not match. A part is damaged: clone the repository again.
  goto fail
)
echo   Unpacking ...
tar -xf "DREAD-Windows.zip"
if not exist "DREAD\DREAD.pck" (
  echo   Could not unpack by itself. Right-click DREAD-Windows.zip and choose Extract All.
  goto fail
)
echo.
echo   Done. The game is in:  %~dp0DREAD
echo   Starting DREAD.exe ...
start "" /d "%~dp0DREAD" "%~dp0DREAD\DREAD.exe"
timeout /t 6 >nul
exit /b 0
:fail
echo.
pause
exit /b 1
