# 📱 Guide de connexion - Agent Marco Labour

## 👤 Informations de connexion

**Agent Marco Labour**
- **Téléphone :** `+22870123456`
- **Mot de passe :** `Marco2025!`
- **Rôle :** Livreur
- **Code employé :** LIV-000002

## 🔧 Configuration de l'application mobile

### 1. Configuration de l'API

L'application mobile doit se connecter à l'API. Selon votre environnement :

#### A. Émulateur Android/iOS (sur le même PC)
```dart
// Dans lib/services/api_service.dart
static const String baseUrl = 'http://10.0.2.2:5000/api'; // Android Emulator
// OU
static const String baseUrl = 'http://127.0.0.1:5000/api'; // iOS Simulator
```

#### B. Appareil physique (même réseau WiFi)
```dart
// Remplacez XXX.XXX.XXX.XXX par l'IP de votre PC
static const String baseUrl = 'http://XXX.XXX.XXX.XXX:5000/api';
```

Pour trouver l'IP de votre PC :
```bash
# Windows
ipconfig

# Recherchez "Adresse IPv4" dans la section WiFi ou Ethernet
# Exemple : 192.168.1.100
```

#### C. Configuration actuelle (localhost)
```dart
static const String baseUrl = 'http://localhost:5000/api';
```
⚠️ **Fonctionne uniquement en développement sur le même PC**

### 2. Mise à jour de la configuration

Modifiez le fichier `lib/services/api_service.dart` :

```dart
class ApiService {
  // Choisissez l'URL appropriée selon votre environnement
  static const String baseUrl = 'http://10.0.2.2:5000/api'; // Android Emulator
  // static const String baseUrl = 'http://192.168.1.100:5000/api'; // Appareil physique
  // static const String baseUrl = 'http://localhost:5000/api'; // Développement local
  
  // ... reste du code
}
```

### 3. Configuration CORS de l'API

L'API est déjà configurée pour accepter les connexions mobiles :
- `http://localhost:8080`
- `http://localhost:8081`
- `http://127.0.0.1:8080`
- `http://127.0.0.1:8081`

Si vous utilisez une IP différente, ajoutez-la dans `app/__init__.py` :

```python
cors.init_app(app, resources={
    r"/api/*": {
        "origins": [
            "http://localhost:5173",  # Frontend web
            "http://localhost:8080",  # Application mobile
            "http://192.168.1.100:8080",  # Votre IP mobile
            # Ajoutez d'autres IPs si nécessaire
        ],
        "methods": ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
        "allow_headers": ["Content-Type", "Authorization"]
    }
})
```

## 🚀 Test de connexion

### 1. Démarrer l'API
```bash
cd Esssivi_Api-main
python run.py
```

### 2. Tester depuis l'application mobile

1. **Ouvrez l'application mobile**
2. **Entrez les identifiants :**
   - Téléphone : `+22870123456`
   - Mot de passe : `Marco2025!`
3. **Cliquez sur "Se connecter"**
4. **Entrez le code OTP** (affiché dans les logs de l'API en mode debug)

### 3. Test manuel de l'API

Vous pouvez tester l'API depuis un navigateur mobile ou un outil comme Postman :

```bash
# Test de santé
GET http://VOTRE_IP:5000/api/auth/me

# Test de connexion
POST http://VOTRE_IP:5000/api/auth/login
Content-Type: application/json

{
  "phone": "+22870123456",
  "password": "Marco2025!"
}
```

## 🔍 Dépannage

### Erreur "Network Error" ou "Connection refused"

1. **Vérifiez que l'API est démarrée**
   ```bash
   # Doit afficher quelque chose comme :
   # * Running on http://127.0.0.1:5000
   ```

2. **Vérifiez l'URL dans api_service.dart**
   - Utilisez l'IP correcte de votre machine
   - Assurez-vous que le port 5000 est accessible

3. **Vérifiez le firewall Windows**
   - Autorisez Python à travers le firewall
   - Ou désactivez temporairement le firewall pour tester

### Erreur CORS

Si vous voyez des erreurs CORS dans les logs :

1. **Ajoutez l'origine dans app/__init__.py**
2. **Redémarrez l'API**
3. **Testez à nouveau**

### Erreur d'authentification

1. **Vérifiez les identifiants**
   - Téléphone : `+22870123456`
   - Mot de passe : `Marco2025!`

2. **Vérifiez que l'agent existe**
   ```bash
   cd Esssivi_Api-main
   python check_users.py
   ```

## 📱 Fonctionnalités disponibles

Une fois connecté, Marco pourra :

- ✅ **Voir son profil** et ses informations
- ✅ **Démarrer/arrêter une tournée**
- ✅ **Enregistrer des livraisons**
- ✅ **Gérer les clients**
- ✅ **Voir ses statistiques**
- ✅ **Synchroniser les données hors ligne**

## 🆘 Support

Si Marco rencontre des problèmes :

1. **Vérifiez les logs de l'API** dans le terminal
2. **Vérifiez les logs de l'application mobile** dans la console de développement
3. **Testez la connexion réseau** entre l'appareil et le PC
4. **Contactez l'administrateur** avec les détails de l'erreur

---

**Créé le :** 24 janvier 2026  
**Agent :** Marco Labour  
**Code employé :** LIV-000002