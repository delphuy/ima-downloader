@echo off
chcp 65001 >nul 2>&1
cd /d "%~dp0"

REM ============================================================
REM   IMA Knowledge Base Downloader - Launcher
REM   Fresh machine: install Python, then double-click this file.
REM   It auto-checks dependencies, auto-installs missing ones,
REM   and launches the GUI.
REM ============================================================

REM --- 1. Find Python: prefer python on PATH, fall back to the py launcher ---
set "PYCMD="
python --version >nul 2>&1
if not errorlevel 1 set "PYCMD=python"
if not defined PYCMD (
    py -3 --version >nul 2>&1
    if not errorlevel 1 set "PYCMD=py -3"
)
if not defined PYCMD (
    color 0c
    echo.
    echo [ERROR] Python not found.
    echo   Install it from https://www.python.org/downloads/
    echo   Keep the default py launcher, or check "Add Python to PATH"
    echo   during install - start.bat supports both.
    echo.
    pause
    exit /b 1
)
echo [OK] Python installed [%PYCMD%]

REM --- 2. Check / install dependencies ---
echo.
echo [1/2] Checking dependencies...
%PYCMD% -c "import requests, cryptography, pypdf, PIL" >nul 2>&1
if errorlevel 1 (
    echo     Installing dependencies from requirements.txt...
    %PYCMD% -m pip install -r requirements.txt >nul 2>&1
    if errorlevel 1 (
        color 0c
        echo.
        echo [ERROR] pip install failed. Run manually:
        echo   %PYCMD% -m pip install -r requirements.txt
        echo.
        pause
        exit /b 1
    )
)
echo [OK] Dependencies ready

REM --- 3. Launch GUI: windowless first, console fallback shows errors ---
echo.
echo [2/2] Launching GUI...
if "%PYCMD%"=="python" (
    start "" /min pythonw.exe gui.py
) else (
    start "" /min pyw.exe -3 gui.py
)
if errorlevel 1 (
    echo.
    echo [WARNING] windowless launch failed - trying console python, errors will show...
    %PYCMD% gui.py
    pause
) else (
    echo [OK] GUI launched.
    echo If no window appears, run in a terminal:  %PYCMD% gui.py
)
