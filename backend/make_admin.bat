@echo off
cd /d "%~dp0"

if not exist "venv\Scripts\activate.bat" (
    echo Virtual environment not found! Please run 'python -m venv venv' first.
    pause
    exit /b
)

call venv\Scripts\activate
python promote_admin.py
pause
