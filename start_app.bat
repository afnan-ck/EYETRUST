@echo off
title EyeTrust App Launcher
echo ================================================
echo          EyeTrust - Full Stack Launcher
echo ================================================
echo.

:: Start the backend server in a new window
echo [1/2] Starting Backend Server...
start "Backend Server" cmd /k "cd /d %~dp0backend && .\venv\Scripts\python.exe app.py"

:: Wait a few seconds for the backend to initialize
echo Waiting for backend to start...
timeout /t 3 /nobreak > nul

:: Check if backend is running
echo.
echo [2/2] Backend should be running on http://localhost:5000
echo.
echo ================================================
echo  Backend is running in a separate window.
echo  You can now run your Flutter app!
echo.
echo  To stop the backend, close the "Backend Server" window.
echo ================================================
echo.
pause
