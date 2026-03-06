@echo off
echo Verifying Database Connection...
cd /d "%~dp0"

if not exist "venv\Scripts\activate.bat" (
    echo Virtual environment not found!
    pause
    exit /b
)

call venv\Scripts\activate
python verify_db_connection.py
pause
