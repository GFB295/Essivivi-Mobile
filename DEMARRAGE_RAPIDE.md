# ⚡ Démarrage rapide - Application mobile ESSIVI

## 🚀 Méthode 1 : Script automatique (Recommandé)

### Windows
```bash
# Double-cliquez sur le fichier ou exécutez :
start_mobile_app.bat
```

### Linux/Mac
```bash
python start_mobile_app.py
```

## 🚀 Méthode 2 : Commandes manuelles

### Étape 1 : Démarrer l'API
```bash
# Terminal 1
cd Esssivi_Api-main
python run.py
```

### Étape 2 : Démarrer l'application mobile
```bash
# Terminal 2
cd ESSIVI-Mobile/essivi_agent_app
flutter pub get
flutter run
```

## 📱 Test rapide

### Identifiants de test
- **Téléphone :** `+22870123456`
- **Mot de passe :** `Marco2025!`
- **Code OTP :** Voir logs de l'API

### Vérification
1. ✅ Application se lance
2. ✅ Écran de connexion s'affiche
3. ✅ Connexion réussie avec Marco
4. ✅ Tableau de bord accessible

## 🔧 Dépannage express

### Problème : Flutter non trouvé
```bash
# Installer Flutter
# https://flutter.dev/docs/get-started/install
```

### Problème : Pas d'appareils
```bash
# Démarrer un émulateur Android
flutter emulators --launch <emulator_name>

# Ou connecter un appareil physique en USB
```

### Problème : API non accessible
```bash
# Vérifier que l'API est démarrée
curl http://localhost:5000/api/mobile/version
```

## 📞 Support rapide

**Si ça ne marche pas :**
1. Vérifiez que Flutter est installé : `flutter --version`
2. Vérifiez qu'un appareil est connecté : `flutter devices`
3. Vérifiez que l'API fonctionne : `curl http://localhost:5000/api/mobile/version`

---

**🎯 Objectif :** Application mobile fonctionnelle en 2 minutes !  
**📱 Test :** Connexion Marco Labour réussie