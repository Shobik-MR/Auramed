@echo off
echo Starting MedoCare Backend Server...
echo.

REM Check if Node.js is installed
node --version >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: Node.js is not installed or not in PATH
    echo Please install Node.js from https://nodejs.org/
    pause
    exit /b 1
)

REM Navigate to backend directory
cd /d "%~dp0backend"

REM Check if package.json exists
if not exist "package.json" (
    echo Error: package.json not found in backend directory
    echo Please ensure you're running this script from the correct location
    pause
    exit /b 1
)

REM Install dependencies if node_modules doesn't exist
if not exist "node_modules" (
    echo Installing dependencies...
    npm install
    if %errorlevel% neq 0 (
        echo Error: Failed to install dependencies
        pause
        exit /b 1
    )
)

REM Check if .env file exists
if not exist ".env" (
    echo Warning: .env file not found
    echo Copying .env.example to .env...
    copy ".env.example" ".env"
    echo Please edit .env file with your actual configuration values
)

echo.
echo Starting MedoCare Backend Server...
echo Server will be available at: http://localhost:3000
echo.
echo API Endpoints:
echo - GET  /hospitals/nearby
echo - GET  /beds/live  
echo - POST /match-hospital-by-emergency
echo - GET  /eta
echo - POST /precheckin
echo.
echo Press Ctrl+C to stop the server
echo.

REM Start the server
npm start

pause