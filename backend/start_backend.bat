@echo off
title EyeTrust Backend Server
echo ================================================
echo        EyeTrust Backend Server
echo ================================================
echo.

cd /d "%~dp0"

if not exist "venv\Scripts\python.exe" (
    echo ERROR: Virtual environment not found!
    echo Please run: python -m venv venv
    pause
    exit /b 1
)

echo Starting Flask server on port 5000...
echo Press Ctrl+C to stop the server.
echo.

.\venv\Scripts\python.exe app.py
