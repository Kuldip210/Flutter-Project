@echo off
echo ====================================================
echo Starting Smart Agriculture Backend & ML Services...
echo ====================================================
echo.

echo 1. Starting Python ML Services (Ports 4000 & 5000)...
start "Agri ML Services (4000 & 5000)" cmd /k "python ml_service\start_ml.py"

echo 2. Starting Express Node.js Server (Port 6070)...
start "Agri Express Server (6070)" cmd /k "npm start"

echo.
echo ====================================================
echo Services are booting up:
echo  - Node.js API: http://localhost:6070
echo  - ML Disease API: http://localhost:4000/predict
echo  - ML Fertilizer API: http://localhost:5000/predict_fertilizer
echo ====================================================
pause
