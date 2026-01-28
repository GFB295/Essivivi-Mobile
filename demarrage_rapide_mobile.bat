@echo off
echo.
echo ========================================
echo   DEMARRAGE RAPIDE MOBILE ESSIVI
echo ========================================
echo.

echo 🚀 Démarrage de l'application mobile ESSIVI...
echo.

REM Vérifier si l'API est démarrée
echo 🔍 Vérification de l'API...
curl -s http://localhost:5000/api/mobile/version >nul 2>&1
if %errorlevel% equ 0 (
    echo ✅ API accessible
) else (
    echo ❌ API non accessible
    echo 💡 Démarrez l'API avec: cd ..\Esssivi_Api-main ^&^& python run.py
    pause
    exit /b 1
)

echo.
echo 📱 Options de démarrage:
echo.
echo 1. 🌐 Test Web (Rapide - 30 secondes)
echo 2. 📱 Application Flutter (Complet - 2-5 minutes)
echo 3. 🧪 Test des API seulement
echo.

set /p choice="Choisissez une option (1-3): "

if "%choice%"=="1" goto web_test
if "%choice%"=="2" goto flutter_app
if "%choice%"=="3" goto api_test

echo ❌ Choix invalide
pause
exit /b 1

:web_test
echo.
echo 🌐 Ouverture du test web...
start test_mobile_web.html
echo.
echo ✅ Test web ouvert dans votre navigateur
echo 📱 Testez avec Marco Labour:
echo    Téléphone: +22870123456
echo    Mot de passe: Marco2025!
echo.
pause
exit /b 0

:flutter_app
echo.
echo 📱 Démarrage de l'application Flutter...
cd essivi_agent_app
flutter pub get
echo.
echo 🚀 Lancement sur Chrome...
flutter run -d chrome
pause
exit /b 0

:api_test
echo.
echo 🧪 Test des API mobiles...
echo.
curl -X GET http://localhost:5000/api/mobile/version
echo.
echo.
curl -X POST http://localhost:5000/api/mobile/validate-agent -H "Content-Type: application/json" -d "{\"phone\": \"+22870123456\"}"
echo.
echo.
echo ✅ Tests API terminés
pause
exit /b 0