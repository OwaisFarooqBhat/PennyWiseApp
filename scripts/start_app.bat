@echo off
echo Starting PennyWise Application...
echo.

echo Starting Backend Server...
start "Backend" cmd /k "cd Backend && npm install && npm run dev"

echo Waiting for backend to start...
timeout /t 5 /nobreak > nul

echo Starting Frontend...
start "Frontend" cmd /k "cd Frontend && flutter pub get && flutter run -d chrome"

echo.
echo Both services are starting...
echo Backend: http://localhost:5000
echo Frontend: Will open in Chrome
echo.
pause