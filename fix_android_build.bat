@echo off
echo ========================================
echo    ESSIVI - Correction Build Android
echo ========================================
echo.

cd /d "%~dp0essivi_agent_app"

echo [1/8] Sauvegarde des fichiers existants...
if exist android\build.gradle copy android\build.gradle android\build.gradle.backup >nul
if exist android\app\build.gradle copy android\app\build.gradle android\app\build.gradle.backup >nul
if exist android\gradle\wrapper\gradle-wrapper.properties copy android\gradle\wrapper\gradle-wrapper.properties android\gradle\wrapper\gradle-wrapper.properties.backup >nul
if exist pubspec.yaml copy pubspec.yaml pubspec.yaml.backup >nul
echo    ✅ Sauvegarde terminée

echo.
echo [2/8] Application des nouveaux fichiers de configuration...
copy android\build_fixed.gradle android\build.gradle >nul
copy android\app\build_fixed.gradle android\app\build.gradle >nul
copy android\gradle\wrapper\gradle-wrapper_fixed.properties android\gradle\wrapper\gradle-wrapper.properties >nul
copy android\settings_fixed.gradle android\settings.gradle >nul
copy pubspec_android_fixed.yaml pubspec.yaml >nul
echo    ✅ Fichiers de configuration mis à jour

echo.
echo [3/8] Création du fichier gradle.properties...
(
echo # Configuration réseau optimisée
echo org.gradle.jvmargs=-Xmx4096m -XX:MaxPermSize=512m -XX:+HeapDumpOnOutOfMemoryError -Dfile.encoding=UTF-8
echo org.gradle.parallel=true
echo org.gradle.daemon=true
echo org.gradle.configureondemand=true
echo.
echo # Configuration timeout
echo systemProp.http.connectionTimeout=60000
echo systemProp.http.socketTimeout=60000
echo systemProp.https.connectionTimeout=60000
echo systemProp.https.socketTimeout=60000
echo.
echo # Configuration Android
echo android.useAndroidX=true
echo android.enableJetifier=true
echo android.enableR8=true
) > android\gradle.properties
echo    ✅ gradle.properties créé

echo.
echo [4/8] Nettoyage Flutter...
flutter clean >nul 2>&1
if exist .dart_tool rmdir /s /q .dart_tool >nul 2>&1
if exist build rmdir /s /q build >nul 2>&1
if exist pubspec.lock del pubspec.lock >nul 2>&1
echo    ✅ Nettoyage Flutter terminé

echo.
echo [5/8] Nettoyage Gradle...
cd android
if exist .gradle rmdir /s /q .gradle >nul 2>&1
gradlew clean >nul 2>&1
cd ..
echo    ✅ Nettoyage Gradle terminé

echo.
echo [6/8] Installation des dépendances...
flutter pub get
echo    ✅ Dépendances installées

echo.
echo [7/8] Vérification de la configuration...
flutter doctor
echo    ✅ Vérification terminée

echo.
echo [8/8] Test de build debug...
echo    Tentative de build debug...
flutter build apk --debug
if %ERRORLEVEL% EQU 0 (
    echo    ✅ Build debug réussi !
    echo.
    echo ========================================
    echo         CORRECTION TERMINÉE !
    echo ========================================
    echo.
    echo ✅ Tous les problèmes ont été corrigés
    echo ✅ L'application peut maintenant être compilée
    echo ✅ Fichiers sauvegardés avec extension .backup
    echo.
    echo Commandes utiles :
    echo   flutter build apk --debug    : Build debug
    echo   flutter build apk --release  : Build release
    echo   flutter install              : Installer sur appareil
    echo.
) else (
    echo    ❌ Build debug échoué
    echo.
    echo Vérifiez les erreurs ci-dessus et consultez le guide :
    echo ANDROID_BUILD_FIX_GUIDE.md
    echo.
    echo Pour restaurer les anciens fichiers :
    echo   copy android\build.gradle.backup android\build.gradle
    echo   copy android\app\build.gradle.backup android\app\build.gradle
    echo   copy pubspec.yaml.backup pubspec.yaml
)

pause