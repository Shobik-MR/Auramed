@echo off
echo Starting MedoCare Flutter Application...
echo.

REM Check if Flutter is installed
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: Flutter is not installed or not in PATH
    echo Please install Flutter from https://flutter.dev/docs/get-started/install
    pause
    exit /b 1
)

REM Navigate to frontend directory
cd /d "%~dp0frontend"

REM Check if pubspec.yaml exists
if not exist "pubspec.yaml" (
    echo Error: pubspec.yaml not found in frontend directory
    echo Please ensure you're running this script from the correct location
    pause
    exit /b 1
)

REM Get Flutter dependencies
echo Installing Flutter dependencies...
flutter pub get
if %errorlevel% neq 0 (
    echo Error: Failed to get Flutter dependencies
    pause
    exit /b 1
)

echo.
echo Flutter dependencies installed successfully!
echo.
echo Available commands:
echo 1. Run on connected device/emulator: flutter run
echo 2. Run on Chrome (web): flutter run -d chrome
echo 3. Build APK: flutter build apk
echo 4. Build for web: flutter build web
echo.

REM Check for connected devices
echo Checking for connected devices...
flutter devices

echo.
echo Starting MedoCare Flutter app...
echo Make sure your backend server is running on http://localhost:3000
echo.

REM Start the Flutter app
flutter run

pause