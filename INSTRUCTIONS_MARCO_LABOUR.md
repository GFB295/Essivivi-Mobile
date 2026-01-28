# 📱 Instructions de connexion - Agent Marco Labour

## 👤 Vos informations de connexion

**Nom :** Marco Labour  
**Code employé :** LIV-000002  
**Téléphone :** `+22870123456`  
**Mot de passe :** `Marco2025!`  
**Rôle :** Livreur ESSIVI-Sarl

## 📱 Comment se connecter à l'application mobile

### Étape 1 : Ouvrir l'application
1. Lancez l'application ESSIVI Agent sur votre téléphone
2. Vous arriverez sur l'écran de connexion

### Étape 2 : Saisir vos identifiants
1. **Numéro de téléphone :** Tapez `+22870123456`
2. **Mot de passe :** Tapez `Marco2025!`
3. Appuyez sur **"Se connecter"**

### Étape 3 : Vérification OTP
1. Un code de vérification à 6 chiffres sera envoyé par SMS
2. Saisissez ce code dans l'application
3. Appuyez sur **"Vérifier"**

### Étape 4 : Accès à l'application
Une fois connecté, vous aurez accès à :
- 📊 **Tableau de bord** avec vos statistiques
- 🚚 **Gestion des tournées** (démarrer/arrêter)
- 📦 **Enregistrement des livraisons**
- 👥 **Gestion des clients**
- 📱 **Votre profil**

## 🔧 Configuration technique (pour l'administrateur)

### Configuration actuelle
- **URL de l'API :** `http://192.168.86.24:5000/api`
- **Compte créé :** ✅ Actif et vérifié
- **CORS configuré :** ✅ Pour l'IP réseau
- **Tests de connexion :** ✅ Tous passés

### Fichiers modifiés
- `lib/services/api_service.dart` - URL de l'API mise à jour
- `app/__init__.py` - Configuration CORS étendue

## 🚀 Fonctionnalités disponibles

### 1. Gestion des tournées
- **Démarrer une tournée :** Enregistre votre position de départ
- **Arrêter une tournée :** Enregistre votre position de fin
- **Suivi GPS :** Votre position est suivie pendant la tournée

### 2. Enregistrement des livraisons
- **Nouvelle livraison :** Créer une livraison pour un client
- **Signature client :** Capturer la signature de réception
- **Photo de preuve :** Prendre une photo de la livraison
- **Géolocalisation :** Position automatique de la livraison

### 3. Gestion des clients
- **Rechercher un client :** Par nom ou téléphone
- **Créer un nouveau client :** Ajouter un client sur le terrain
- **Historique client :** Voir les livraisons précédentes

### 4. Synchronisation
- **Mode hors ligne :** L'application fonctionne sans internet
- **Synchronisation automatique :** Dès que la connexion revient
- **Sauvegarde locale :** Toutes les données sont sauvées localement

## 📊 Statistiques disponibles

Dans votre tableau de bord, vous verrez :
- 📦 **Livraisons du jour**
- 🎯 **Taux de réussite**
- 🕐 **Temps moyen par livraison**
- 💰 **Chiffre d'affaires généré**
- 📍 **Distance parcourue**

## 🆘 En cas de problème

### Problème de connexion
1. **Vérifiez votre connexion internet**
2. **Vérifiez vos identifiants :**
   - Téléphone : `+22870123456`
   - Mot de passe : `Marco2025!`
3. **Contactez l'administrateur** si le problème persiste

### Code OTP non reçu
1. **Vérifiez votre réseau mobile**
2. **Attendez quelques minutes** et réessayez
3. **En mode développement :** Le code OTP s'affiche dans l'application

### Application qui plante
1. **Fermez et relancez l'application**
2. **Vérifiez que vous avez la dernière version**
3. **Redémarrez votre téléphone** si nécessaire

### Données non synchronisées
1. **Vérifiez votre connexion internet**
2. **Ouvrez l'application** pour forcer la synchronisation
3. **Les données sont sauvées localement** et se synchroniseront automatiquement

## 📞 Support technique

**Administrateur système :** Super Admin  
**Téléphone :** +22879461404  
**Email :** admin@essivi.com

**En cas d'urgence :**
1. Contactez l'administrateur
2. Décrivez le problème précisément
3. Mentionnez votre code employé : **LIV-000002**

## 🔒 Sécurité

- **Ne partagez jamais** vos identifiants de connexion
- **Déconnectez-vous** à la fin de votre service
- **Signalez** tout comportement suspect de l'application
- **Changez votre mot de passe** régulièrement

---

**Date de création du compte :** 24 janvier 2026  
**Version du guide :** 1.0  
**Dernière mise à jour :** 24 janvier 2026