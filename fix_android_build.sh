#!/bin/bash

echo "========================================"
echo "   ESSIVI - Correction Build Android"
echo "========================================"
echo

cd "$(dirname "$0")/essivi_agent_app"

echo "[1/8] Sauvegarde des fichiers existants..."
[ -f android/build.gradle ] && cp android/build.gradle android/build.gradle.backup
[ -f android/app/build.gradle ] && cp android/app/build.gradle android/app/build.gradle.backup
[ -f android/gradle/wrapper/gradle-wrapper.properties ] && cp android/gradle/wrapper/gradle-wrapper.properties android/gradle/wrapper/gradle-wrapper.properties.backup
[ -f pubspec.yaml ] && cp pubspec.yaml pubspec.yaml.backup
echo "   ✅ Sauvegarde terminée"

echo
echo "[2/8] Application des nouveaux fichiers de configuration..."
cp android/build_fixed.gradle android/build.gradle
cp android/app/build_fixed.gradle android/app/build.gradle
cp android/gradle/wrapper/gradle-wrapper_fixed.properties android/gradle/wrapper/gradle-wrapper.properties
cp android/settings_fixed.gradle android/settings.gradle
cp pubspec_android_fixed.yaml pubspec.yaml
echo "   ✅ Fichiers de configuration mis à jour"

echo
echo "[3/8] Création du fichier gradle.properties..."
cat > android/gradle.properties << EOF
# Configuration réseau optimisée
org.gradle.jvmargs=-Xmx4096m -XX:MaxPermSize=512m -XX:+HeapDumpOnOutOfMemoryError -Dfile.encoding=UTF-8
org.gradle.parallel=true
org.gradle.daemon=true
org.gradle.configureondemand=true

# Configuration timeout
systemProp.http.connectionTimeout=60000
systemProp.http.socketTimeout=60000
systemProp.https.connectionTimeout=60000
systemProp.https.socketTimeout=60000

# Configuration Android
android.useAndroidX=true
android.enableJetifier=true
android.enableR8=true
EOF
echo "   ✅ gradle.properties créé"

echo
echo "[4/8] Nettoyage Flutter..."
flutter clean > /dev/null 2>&1
rm -rf .dart_tool/ > /dev/null 2>&1
rm -rf build/ > /dev/null 2>&1
rm -f pubspec.lock > /dev/null 2>&1
echo "   ✅ Nettoyage Flutter terminé"

echo
echo "[5/8] Nettoyage Gradle..."
cd android
rm -rf .gradle/ > /dev/null 2>&1
./gradlew clean > /dev/null 2>&1
cd ..
echo "   ✅ Nettoyage Gradle terminé"

echo
echo "[6/8] Installation des dépendances..."
flutter pub get
echo "   ✅ Dépendances installées"

echo
echo "[7/8] Vérification de la configuration..."
flutter doctor
echo "   ✅ Vérification terminée"

echo
echo "[8/8] Test de build debug..."
echo "   Tentative de build debug..."
if flutter build apk --debug; then
    echo "   ✅ Build debug réussi !"
    echo
    echo "========================================"
    echo "        CORRECTION TERMINÉE !"
    echo "========================================"
    echo
    echo "✅ Tous les problèmes ont été corrigés"
    echo "✅ L'application peut maintenant être compilée"
    echo "✅ Fichiers sauvegardés avec extension .backup"
    echo
    echo "Commandes utiles :"
    echo "  flutter build apk --debug    : Build debug"
    echo "  flutter build apk --release  : Build release"
    echo "  flutter install              : Installer sur appareil"
    echo
else
    echo "   ❌ Build debug échoué"
    echo
    echo "Vérifiez les erreurs ci-dessus et consultez le guide :"
    echo "ANDROID_BUILD_FIX_GUIDE.md"
    echo
    echo "Pour restaurer les anciens fichiers :"
    echo "  cp android/build.gradle.backup android/build.gradle"
    echo "  cp android/app/build.gradle.backup android/app/build.gradle"
    echo "  cp pubspec.yaml.backup pubspec.yaml"
fi

echo
read -p "Appuyez sur Entrée pour continuer..."