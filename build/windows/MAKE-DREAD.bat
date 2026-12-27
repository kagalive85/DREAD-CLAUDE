@echo off
setlocal
title DREAD
cd /d "%~dp0"
echo.
if exist "DREAD\DREAD.pck" goto update
echo   Joining 7 parts into DREAD-Windows.zip ...
if not exist "DREAD-Windows.zip.001" goto missing
if not exist "DREAD-Windows.zip.002" goto missing
if not exist "DREAD-Windows.zip.003" goto missing
if not exist "DREAD-Windows.zip.004" goto missing
if not exist "DREAD-Windows.zip.005" goto missing
if not exist "DREAD-Windows.zip.006" goto missing
if not exist "DREAD-Windows.zip.007" goto missing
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
:update
echo   Bringing it up to date ...
tar -xf "DREAD-UPDATE.zip"
if errorlevel 1 (
  echo   Could not replace DREAD.exe. Close the game if it is running, then try again.
  goto fail
)
echo.
echo   Done. The game is in:  %~dp0DREAD
echo   Starting DREAD.exe ...
start "" /d "%~dp0DREAD" "%~dp0DREAD\DREAD.exe"
timeout /t 6 >nul
exit /b 0
:missing
echo   A part is missing. All seven files DREAD-Windows.zip.001 to .007 must be in this folder.
echo   Clone or download the repository again.
:fail
echo.
pause
exit /b 1
