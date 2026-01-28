@echo off
echo.
echo ========================================
echo   DEMARRAGE APPLICATION MOBILE ESSIVI
echo ========================================
echo.

REM Vérifier si Flutter est installé
flutter --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Flutter n'est pas installé ou pas dans le PATH
    echo 💡 Installez Flutter: https://flutter.dev/docs/get-started/install
    pause
    exit /b 1
)

echo ✅ Flutter détecté
echo.

REM Aller dans le dossier de l'application
if not exist "essivi_agent_app" (
    echo ❌ Dossier essivi_agent_app non trouvé
    pause
    exit /b 1
)

cd essivi_agent_app

echo 📦 Installation des dépendances...
flutter pub get
if %errorlevel% neq 0 (
    echo ❌ Erreur lors de l'installation des dépendances
    pause
    exit /b 1
)

echo ✅ Dépendances installées
echo.

echo 📱 Détection des appareils...
flutter devices
echo.

echo 🚀 Démarrage de l'application...
echo.
echo ==========================================
echo   INSTRUCTIONS DE TEST
echo ==========================================
echo 1. Attendez que l'application se lance
echo 2. Utilisez ces identifiants:
echo    📱 Téléphone: +22870123456
echo    🔑 Mot de passe: Marco2025!
echo 3. Le code OTP s'affiche dans les logs API
echo ==========================================
echo.

REM Démarrer l'application Flutter
flutter run

echo.
echo 🎉 Application fermée
pause