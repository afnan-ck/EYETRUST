@echo off
echo Starting Backend Server...
cd /d "%~dp0"

if not exist "venv\Scripts\activate.bat" (
    echo Virtual environment not found! Please run 'python -m venv venv' first.
    pause
    exit /b
)

call venv\Scripts\activate
python verify_db_connection.py
if %errorlevel% neq 0 (
    echo Database connection failed!
    pause
    exit /b
)

echo Starting Flask App...
python app.py
