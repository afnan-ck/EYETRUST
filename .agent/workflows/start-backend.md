---
description: How to start the backend server before running the Flutter app
---

# Starting the Backend Server

The backend must be running before you can use the Flutter app. Here's how:

## Quick Start (Recommended)

// turbo
1. Double-click `start_app.bat` in the project root folder (`c:\Users\Acer\affiliate_app\`)
   - This starts the backend server in a separate window automatically

## Manual Start

// turbo
1. Open a terminal in the backend folder:
   ```
   cd c:\Users\Acer\affiliate_app\backend
   ```

// turbo
2. Start the Flask server:
   ```
   .\venv\Scripts\python.exe app.py
   ```

3. Keep this terminal window open while using the app

## Verify Backend is Running

The backend is running successfully if you see:
```
 * Running on http://127.0.0.1:5000
 * Running on http://192.168.1.x:5000
```

## Troubleshooting

If you get "Connection timed out" in the Flutter app:
1. Check if the backend terminal window is open
2. Look for error messages in the backend terminal
3. Restart the backend with `start_backend.bat`
