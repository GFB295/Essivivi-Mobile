# ESSIVI Mobile Applications

Applications mobiles pour le système de distribution d'eau ESSIVI-Sarl.

## Structure du projet

```
ESSIVI-Mobile/
├── essivi_agent_app/          # Application Agent Commercial (Livreur)
├── essivi_client_app/         # Application Client
└── README.md
```

## Applications

### 1. ESSIVI Agent App (Livreurs)

Application mobile pour les agents commerciaux/livreurs d'ESSIVI-Sarl.

#### Fonctionnalités principales

**Authentification**
- Connexion sécurisée avec téléphone et mot de passe
- Authentification à deux facteurs (2FA) avec OTP
- Session persistante
- Déconnexion automatique après inactivité

**Gestion du profil**
- Visualisation des informations personnelles
- Modification du mot de passe
- Mise à jour de la photo de profil
- Informations du tricycle assigné

**Gestion des tournées**
- Démarrage/fin de tournée avec GPS
- Suivi en temps réel de la position
- Récapitulatif de la journée

**Gestion des livraisons**
- Enregistrement de livraison avec formulaire complet
- Capture GPS automatique
- Photo du lieu de dépôt (optionnel)
- Signature client (optionnel)
- Validation par proximité (2 mètres)

**Mode hors ligne**
- Fonctionnement complet sans connexion
- Synchronisation automatique au retour de connexion
- Stockage local sécurisé

**Tableau de bord**
- Statistiques du jour/semaine/mois
- Graphiques de performance
- Historique des livraisons

#### Technologies utilisées

- **Framework**: Flutter 3.10+
- **Langage**: Dart
- **State Management**: Provider
- **Base de données locale**: SQLite (sqflite)
- **Stockage sécurisé**: flutter_secure_storage
- **GPS**: geolocator
- **HTTP**: dio
- **Caméra**: camera, image_picker
- **Signature**: signature

#### Installation et configuration

1. **Prérequis**
   ```bash
   # Installer Flutter SDK
   # Configurer Android Studio / VS Code
   # Configurer les émulateurs/appareils
   ```

2. **Installation des dépendances**
   ```bash
   cd essivi_agent_app
   flutter pub get
   ```

3. **Configuration de l'API**
   ```dart
   // lib/services/api_service.dart
   static const String baseUrl = 'http://votre-serveur.com/api/v1';
   ```

4. **Permissions Android**
   ```xml
   <!-- android/app/src/main/AndroidManifest.xml -->
   <uses-permission android:name="android.permission.INTERNET" />
   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
   <uses-permission android:name="android.permission.CAMERA" />
   <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
   ```

5. **Compilation et installation**
   ```bash
   # Mode debug
   flutter run
   
   # Mode release
   flutter build apk --release
   flutter build ios --release
   ```

#### Structure du code

```
lib/
├── main.dart                  # Point d'entrée
├── models/                    # Modèles de données
│   ├── agent.dart
│   ├── delivery.dart
│   ├── client.dart
│   └── tour.dart
├── services/                  # Services
│   ├── api_service.dart       # Communication API
│   ├── database_service.dart  # Base de données locale
│   └── location_service.dart  # Services GPS
├── providers/                 # State management
│   ├── auth_provider.dart
│   └── tour_provider.dart
├── screens/                   # Écrans
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── home_screen.dart
│   └── ...
├── widgets/                   # Composants réutilisables
│   ├── custom_button.dart
│   ├── custom_text_field.dart
│   └── ...
└── utils/                     # Utilitaires
    ├── app_theme.dart
    └── constants.dart
```

### 2. ESSIVI Client App (Clients)

Application mobile pour les clients/points de distribution.

#### Fonctionnalités principales

**Authentification**
- Inscription avec numéro de téléphone
- Connexion avec code PIN
- Vérification par SMS

**Gestion du profil**
- Informations du point de vente
- Adresse et coordonnées GPS
- Historique client

**Commandes**
- Nouvelle commande avec quantité et date
- Suivi en temps réel de la livraison
- Historique des commandes

**Facturation**
- Consultation des factures
- Historique des paiements
- Export PDF

**Évaluation**
- Noter les livraisons
- Commenter le service
- Signaler des problèmes

## Configuration du serveur

### API Endpoints requis

```
POST /api/v1/auth/login
POST /api/v1/auth/verify-otp
POST /api/v1/auth/logout

GET  /api/v1/agent/profile
PUT  /api/v1/agent/profile
POST /api/v1/agent/change-password

POST /api/v1/tours/start
POST /api/v1/tours/{id}/end
GET  /api/v1/tours/current

POST /api/v1/deliveries
GET  /api/v1/deliveries
POST /api/v1/deliveries/sync

GET  /api/v1/clients
POST /api/v1/clients

POST /api/v1/upload
GET  /api/v1/agent/stats
```

### Base de données

Les applications utilisent SQLite en local pour le mode hors ligne et synchronisent avec l'API REST du serveur.

## Déploiement

### Android

1. **Génération de la clé de signature**
   ```bash
   keytool -genkey -v -keystore essivi-release-key.keystore -alias essivi -keyalg RSA -keysize 2048 -validity 10000
   ```

2. **Configuration Gradle**
   ```gradle
   // android/app/build.gradle
   signingConfigs {
       release {
           keyAlias keystoreProperties['keyAlias']
           keyPassword keystoreProperties['keyPassword']
           storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
           storePassword keystoreProperties['storePassword']
       }
   }
   ```

3. **Build release**
   ```bash
   flutter build apk --release
   flutter build appbundle --release
   ```

### iOS

1. **Configuration Xcode**
   - Ouvrir `ios/Runner.xcworkspace`
   - Configurer les certificats et profils
   - Définir Bundle Identifier

2. **Build release**
   ```bash
   flutter build ios --release
   ```

## Tests

```bash
# Tests unitaires
flutter test

# Tests d'intégration
flutter drive --target=test_driver/app.dart
```

## Maintenance

### Mise à jour des dépendances
```bash
flutter pub upgrade
```

### Nettoyage
```bash
flutter clean
flutter pub get
```

### Analyse du code
```bash
flutter analyze
```

## Support

Pour toute question ou problème :
- Email: dev@essivi.tg
- Documentation: [Wiki du projet]
- Issues: [GitHub Issues]

## Licence

© 2024 ESSIVI-Sarl. Tous droits réservés.