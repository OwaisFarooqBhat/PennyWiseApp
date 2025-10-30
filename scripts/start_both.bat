@echo off
echo Starting PennyWise Backend and Frontend...

start "Backend Server" cmd /k "cd Backend && npm run dev"
timeout /t 3 /nobreak > nul
start "Frontend App" cmd /k "cd Frontend && flutter run"

echo Both servers starting...
pause