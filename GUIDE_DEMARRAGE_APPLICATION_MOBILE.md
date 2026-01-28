# 🚀 Guide de démarrage - Application mobile ESSIVI

## 📋 Prérequis

Avant de démarrer l'application mobile, assurez-vous d'avoir :

### 1. Flutter installé
```bash
# Vérifier l'installation Flutter
flutter --version
flutter doctor
```

### 2. Environnement de développement
- **Android Studio** (pour Android)
- **Xcode** (pour iOS - Mac uniquement)
- **VS Code** avec extensions Flutter/Dart (optionnel)

### 3. Appareils/Émulateurs
- **Émulateur Android** configuré
- **Simulateur iOS** (Mac uniquement)
- **Appareil physique** connecté en USB

## 🔧 Étapes de démarrage

### Étape 1 : Vérifier l'environnement Flutter

```bash
# Aller dans le dossier de l'application
cd ESSIVI-Mobile/essivi_agent_app

# Vérifier l'état de Flutter
flutter doctor
```

**Résultat attendu :**
```
Doctor summary (to see all details, run flutter doctor -v):
[✓] Flutter (Channel stable, 3.x.x)
[✓] Android toolchain - develop for Android devices
[✓] Chrome - develop for the web
[✓] Android Studio (version 2022.x)
[✓] VS Code (version 1.x.x)
[✓] Connected device (1 available)
[✓] Network resources
```

### Étape 2 : Installer les dépendances

```bash
# Installer les packages Flutter
flutter pub get
```

### Étape 3 : Vérifier les appareils disponibles

```bash
# Lister les appareils connectés
flutter devices
```

**Exemples de sortie :**
```
3 connected devices:

sdk gphone64 x86 64 (mobile) • emulator-5554 • android-x64    • Android 13 (API 33) (emulator)
iPhone 14 Pro (mobile)       • iOS Simulator • ios           • com.apple.CoreSimulator.SimRuntime.iOS-16-4 (simulator)
Chrome (web)                 • chrome        • web-javascript • Google Chrome 109.0.5414.119
```

### Étape 4 : Démarrer l'API (OBLIGATOIRE)

**Dans un terminal séparé :**
```bash
# Aller dans le dossier API
cd Esssivi_Api-main

# Démarrer l'API
python run.py
```

**Vérifier que l'API fonctionne :**
```
 * Running on http://127.0.0.1:5000
 * Running on http://192.168.86.24:5000
```

### Étape 5 : Lancer l'application mobile

#### Option A : Émulateur Android
```bash
# Démarrer un émulateur Android (si pas déjà fait)
flutter emulators --launch <emulator_id>

# Lancer l'application
flutter run
```

#### Option B : Appareil physique Android
```bash
# Activer le débogage USB sur l'appareil
# Connecter l'appareil en USB
# Autoriser le débogage sur l'appareil

# Lancer l'application
flutter run
```

#### Option C : Simulateur iOS (Mac uniquement)
```bash
# Ouvrir le simulateur iOS
open -a Simulator

# Lancer l'application
flutter run
```

#### Option D : Choisir l'appareil spécifique
```bash
# Lancer sur un appareil spécifique
flutter run -d <device_id>

# Exemples :
flutter run -d emulator-5554    # Émulateur Android
flutter run -d chrome           # Navigateur web
```

## 📱 Interface de l'application

### Écran de démarrage
1. **Splash Screen** - Logo ESSIVI
2. **Écran de connexion** - Saisie des identifiants

### Connexion
1. **Téléphone :** Format `+228XXXXXXXX`
2. **Mot de passe :** Fourni par l'administrateur
3. **Code OTP :** Reçu par SMS (ou affiché dans les logs API)

### Tableau de bord
- **Statistiques personnelles**
- **Statut de service**
- **Tournée en cours**
- **Livraisons du jour**

## 🧪 Test avec les agents configurés

### Agents disponibles pour test

| Agent | Téléphone | Mot de passe |
|-------|-----------|--------------|
| Marco Labour | `+22870123456` | `Marco2025!` |
| Jean Dupont | `+22890234567` | `Agent2025!` |
| Marie Martin | `+22891345678` | `Agent2025!` |

### Procédure de test
1. **Lancer l'application**
2. **Entrer les identifiants** d'un agent
3. **Récupérer le code OTP** dans les logs de l'API
4. **Se connecter** et explorer les fonctionnalités

## 🔧 Commandes utiles

### Développement
```bash
# Mode debug avec hot reload
flutter run

# Mode release (plus rapide)
flutter run --release

# Nettoyer le cache
flutter clean && flutter pub get

# Analyser le code
flutter analyze

# Formater le code
dart format .
```

### Débogage
```bash
# Logs détaillés
flutter run -v

# Logs de l'application
flutter logs

# Inspecter l'application (web)
flutter run -d chrome --web-renderer html
```

### Build
```bash
# Build Android APK
flutter build apk

# Build Android App Bundle
flutter build appbundle

# Build iOS (Mac uniquement)
flutter build ios
```

## 🔍 Dépannage

### Problème : Flutter non reconnu
```bash
# Ajouter Flutter au PATH
export PATH="$PATH:/path/to/flutter/bin"

# Ou réinstaller Flutter
```

### Problème : Pas d'appareils détectés
```bash
# Android : Vérifier ADB
adb devices

# Redémarrer ADB si nécessaire
adb kill-server
adb start-server

# iOS : Redémarrer le simulateur
```

### Problème : Erreurs de dépendances
```bash
# Nettoyer et réinstaller
flutter clean
flutter pub get

# Mettre à jour Flutter
flutter upgrade
```

### Problème : Erreur de connexion API
1. **Vérifier que l'API est démarrée**
2. **Vérifier l'URL dans `api_service.dart`**
3. **Tester la connectivité réseau**

### Problème : Erreur de build
```bash
# Android : Nettoyer le build
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

## 📊 Surveillance pendant le développement

### Logs de l'API
Surveillez les logs de l'API pour voir les requêtes :
```
[2026-01-24 10:30:15] POST /api/auth/login - 200
[2026-01-24 10:30:16] POST /api/auth/verify-login-otp - 200
[2026-01-24 10:30:17] GET /api/mobile/auth/profile - 200
```

### Logs de l'application
```bash
# Dans un terminal séparé
flutter logs
```

### Performance
```bash
# Profiler les performances
flutter run --profile
```

## 🚀 Démarrage rapide (Résumé)

```bash
# 1. Démarrer l'API
cd Esssivi_Api-main
python run.py

# 2. Dans un nouveau terminal - Démarrer l'app mobile
cd ESSIVI-Mobile/essivi_agent_app
flutter pub get
flutter run

# 3. Tester avec Marco Labour
# Téléphone: +22870123456
# Mot de passe: Marco2025!
# OTP: Voir logs API
```

## 📱 Plateformes supportées

| Plateforme | Statut | Commande |
|------------|--------|----------|
| **Android** | ✅ Testé | `flutter run` |
| **iOS** | ✅ Compatible | `flutter run` (Mac uniquement) |
| **Web** | ⚠️ Limité | `flutter run -d chrome` |
| **Desktop** | ❌ Non supporté | - |

## 📞 Support

Si vous rencontrez des problèmes :

1. **Vérifiez les prérequis** Flutter
2. **Consultez les logs** de l'API et de l'application
3. **Testez la connectivité** réseau
4. **Vérifiez la configuration** dans `api_service.dart`

---

**🎯 Objectif :** Avoir l'application mobile fonctionnelle en moins de 5 minutes !  
**📱 Test rapide :** Connexion avec Marco Labour (`+22870123456` / `Marco2025!`)