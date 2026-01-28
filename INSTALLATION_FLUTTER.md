# 📱 Installation de Flutter pour ESSIVI Mobile

## 🎯 Objectif

Installer Flutter pour pouvoir démarrer l'application mobile ESSIVI.

## 🖥️ Installation sur Windows

### Étape 1 : Télécharger Flutter

1. **Allez sur le site officiel :** https://flutter.dev/docs/get-started/install/windows
2. **Téléchargez le SDK Flutter** (fichier ZIP)
3. **Extrayez le fichier** dans `C:\flutter` (ou un autre dossier de votre choix)

### Étape 2 : Configurer le PATH

1. **Ouvrez les variables d'environnement :**
   - Appuyez sur `Win + R`
   - Tapez `sysdm.cpl` et appuyez sur Entrée
   - Cliquez sur "Variables d'environnement"

2. **Modifiez la variable PATH :**
   - Dans "Variables système", trouvez "Path"
   - Cliquez sur "Modifier"
   - Cliquez sur "Nouveau"
   - Ajoutez : `C:\flutter\bin` (ou le chemin où vous avez extrait Flutter)
   - Cliquez sur "OK" pour tout fermer

3. **Redémarrez votre terminal/PowerShell**

### Étape 3 : Vérifier l'installation

```bash
# Ouvrir un nouveau terminal et taper :
flutter --version
flutter doctor
```

## 🍎 Installation sur macOS

### Méthode 1 : Homebrew (Recommandé)
```bash
# Installer Homebrew si pas déjà fait
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Installer Flutter
brew install --cask flutter

# Vérifier l'installation
flutter --version
flutter doctor
```

### Méthode 2 : Téléchargement manuel
1. Téléchargez Flutter depuis https://flutter.dev/docs/get-started/install/macos
2. Extrayez dans `/Users/[username]/flutter`
3. Ajoutez au PATH dans `~/.zshrc` ou `~/.bash_profile` :
   ```bash
   export PATH="$PATH:/Users/[username]/flutter/bin"
   ```

## 🐧 Installation sur Linux

### Ubuntu/Debian
```bash
# Installer les dépendances
sudo apt update
sudo apt install curl git unzip xz-utils zip libglu1-mesa

# Télécharger Flutter
cd ~
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.16.0-stable.tar.xz
tar xf flutter_linux_3.16.0-stable.tar.xz

# Ajouter au PATH
echo 'export PATH="$PATH:$HOME/flutter/bin"' >> ~/.bashrc
source ~/.bashrc

# Vérifier l'installation
flutter --version
flutter doctor
```

## 🔧 Configuration Android (Obligatoire)

### Installer Android Studio

1. **Téléchargez Android Studio :** https://developer.android.com/studio
2. **Installez Android Studio** avec les composants par défaut
3. **Ouvrez Android Studio** et suivez l'assistant de configuration
4. **Installez les SDK Android** (API 30 ou plus récent)

### Configurer l'émulateur Android

1. **Dans Android Studio :**
   - Allez dans "Tools" > "AVD Manager"
   - Cliquez sur "Create Virtual Device"
   - Choisissez un appareil (ex: Pixel 4)
   - Sélectionnez une image système (API 30+)
   - Cliquez sur "Finish"

2. **Démarrer l'émulateur :**
   - Cliquez sur le bouton "Play" dans AVD Manager
   - Ou via la ligne de commande : `flutter emulators --launch <emulator_name>`

### Accepter les licences Android

```bash
flutter doctor --android-licenses
# Tapez 'y' pour accepter toutes les licences
```

## 🍎 Configuration iOS (Mac uniquement)

### Installer Xcode

1. **Téléchargez Xcode** depuis l'App Store
2. **Ouvrez Xcode** et acceptez les licences
3. **Installez les outils en ligne de commande :**
   ```bash
   sudo xcode-select --install
   ```

### Configurer le simulateur iOS

```bash
# Ouvrir le simulateur
open -a Simulator

# Ou via Flutter
flutter emulators --launch apple_ios_simulator
```

## ✅ Vérification complète

### Commande de diagnostic
```bash
flutter doctor
```

### Résultat attendu
```
Doctor summary (to see all details, run flutter doctor -v):
[✓] Flutter (Channel stable, 3.16.0)
[✓] Windows Version (Installed version of Windows is version 10 or higher)
[✓] Android toolchain - develop for Android devices (Android SDK version 34.0.0)
[✓] Chrome - develop for the web
[✓] Visual Studio - develop Windows apps
[✓] Android Studio (version 2023.1)
[✓] VS Code (version 1.85.0)
[✓] Connected device (2 available)
[✓] Network resources

• No issues found!
```

## 🚀 Test rapide

### Créer une application de test
```bash
# Créer un projet test
flutter create test_app
cd test_app

# Lancer l'application
flutter run
```

## 🔧 Dépannage

### Problème : "flutter" n'est pas reconnu
- **Solution :** Vérifiez que Flutter est dans le PATH
- **Test :** Redémarrez le terminal et tapez `flutter --version`

### Problème : Android licenses non acceptées
```bash
flutter doctor --android-licenses
```

### Problème : Pas d'appareils détectés
```bash
# Vérifier les appareils
flutter devices

# Démarrer un émulateur
flutter emulators
flutter emulators --launch <emulator_name>
```

### Problème : Erreurs de build Android
```bash
# Nettoyer le cache
flutter clean
flutter pub get

# Mettre à jour Flutter
flutter upgrade
```

## 📱 Après l'installation

### Retour à ESSIVI Mobile

Une fois Flutter installé :

```bash
# Aller dans le projet ESSIVI
cd ESSIVI-Mobile

# Lancer le script de démarrage
python start_mobile_app.py

# Ou manuellement :
cd essivi_agent_app
flutter pub get
flutter run
```

## 📊 Temps d'installation estimé

| Composant | Temps |
|-----------|-------|
| **Flutter SDK** | 5-10 minutes |
| **Android Studio** | 15-30 minutes |
| **Configuration** | 5-10 minutes |
| **Premier build** | 5-15 minutes |
| **Total** | 30-65 minutes |

## 📞 Support

Si vous rencontrez des problèmes :

1. **Consultez la documentation officielle :** https://flutter.dev/docs
2. **Vérifiez flutter doctor :** `flutter doctor -v`
3. **Recherchez l'erreur** sur Stack Overflow
4. **Redémarrez** votre terminal/IDE après installation

---

**🎯 Objectif :** Flutter opérationnel pour ESSIVI Mobile  
**✅ Test de réussite :** `flutter doctor` sans erreurs critiques