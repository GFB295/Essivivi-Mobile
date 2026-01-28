# 📱 Guide de création d'agents pour l'application mobile ESSIVI

## 🎯 Objectif

Ce guide explique comment créer des agents qui pourront se connecter à l'application mobile ESSIVI et utiliser toutes les fonctionnalités disponibles.

## 👥 Agents actuellement configurés

### ✅ Agents de test disponibles

| Nom | Téléphone | Mot de passe | Code employé | Statut |
|-----|-----------|--------------|--------------|--------|
| **Marco Labour** | `+22870123456` | `Marco2025!` | LIV-000002 | ✅ Actif |
| **Jean Dupont** | `+22890234567` | `Agent2025!` | LIV-000005 | ✅ Actif |
| **Marie Martin** | `+22891345678` | `Agent2025!` | LIV-000006 | ✅ Actif |

### 🔑 Administrateur

| Nom | Téléphone | Mot de passe | Rôle |
|-----|-----------|--------------|------|
| **Super Admin** | `+22879461404` | `Admin123!` | admin |

## 🚀 Comment créer un nouvel agent

### Méthode 1 : Via l'interface web d'administration

1. **Connectez-vous à l'interface admin**
   - URL : http://localhost:5173
   - Téléphone : `+22879461404`
   - Mot de passe : `Admin123!`

2. **Accédez à la section Agents**
   - Cliquez sur "Agents" dans le menu latéral
   - Cliquez sur "Ajouter un agent"

3. **Remplissez le formulaire**
   ```
   Prénom : [Prénom de l'agent]
   Nom : [Nom de l'agent]
   Téléphone : +228XXXXXXXX (format togolais obligatoire)
   Email : [email]@essivi.com
   Mot de passe : [Mot de passe sécurisé]
   Rôle : Livreur
   ```

4. **Validez la création**
   - L'agent recevra automatiquement un code employé (LIV-XXXXXX)
   - Le compte sera actif et vérifié par défaut

### Méthode 2 : Via script Python (pour les développeurs)

Créez un fichier `create_new_agent.py` :

```python
#!/usr/bin/env python3
import sys
import os
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from app import create_app, db
from app.models.user import User, UserRole
from app.models.livreur import Livreur
from app.utils.auth import hash_password
from datetime import datetime, timezone

def create_agent(phone, password, first_name, last_name, email):
    app = create_app()
    
    with app.app_context():
        # Vérifier si l'agent existe déjà
        existing_user = User.query.filter(
            (User.phone == phone) | (User.email == email)
        ).first()
        
        if existing_user:
            print(f"❌ Un agent existe déjà avec ce téléphone ou email")
            return False
        
        try:
            # Créer l'utilisateur
            user = User(
                phone=phone,
                email=email,
                password_hash=hash_password(password),
                first_name=first_name,
                last_name=last_name,
                role=UserRole.LIVREUR,
                is_active=True,
                is_verified=True,
                created_at=datetime.now(timezone.utc)
            )
            
            db.session.add(user)
            db.session.flush()
            
            # Créer le profil livreur
            employee_code = f"LIV-{user.id:06d}"
            livreur = Livreur(
                user_id=user.id,
                employee_code=employee_code,
                phone=phone,
                email=email,
                is_active=True,
                is_on_duty=False,
                created_at=datetime.now(timezone.utc)
            )
            
            db.session.add(livreur)
            db.session.commit()
            
            print(f"✅ Agent {first_name} {last_name} créé avec succès!")
            print(f"📱 Téléphone: {phone}")
            print(f"🔑 Mot de passe: {password}")
            print(f"🆔 Code employé: {employee_code}")
            
            return True
            
        except Exception as e:
            print(f"❌ Erreur: {str(e)}")
            db.session.rollback()
            return False

# Exemple d'utilisation
if __name__ == "__main__":
    create_agent(
        phone="+22892345678",
        password="NouvelAgent2025!",
        first_name="Nouveau",
        last_name="Agent",
        email="nouvel.agent@essivi.com"
    )
```

## 📱 Configuration de l'application mobile

### 1. URL de l'API

L'application mobile est configurée pour se connecter à :
```
http://192.168.86.24:5000/api
```

### 2. Routes disponibles pour les agents

| Route | Description | Authentification |
|-------|-------------|------------------|
| `POST /auth/login` | Connexion avec téléphone/mot de passe | Non |
| `POST /auth/verify-login-otp` | Vérification du code OTP | Non |
| `POST /mobile/validate-agent` | Validation des identifiants | Non |
| `GET /mobile/auth/profile` | Profil complet de l'agent | Oui |
| `PUT /mobile/profile/update` | Mise à jour du profil | Oui |
| `POST /mobile/location/update` | Mise à jour de la position GPS | Oui |
| `POST /mobile/status/update` | Mise à jour du statut (disponible/en service) | Oui |
| `GET /mobile/stats/dashboard` | Statistiques du tableau de bord | Oui |
| `GET /mobile/ping` | Test de connectivité | Oui |

### 3. Fonctionnalités disponibles

Les agents peuvent utiliser :
- ✅ **Authentification sécurisée** avec OTP
- ✅ **Gestion du profil** (nom, email, etc.)
- ✅ **Suivi GPS** en temps réel
- ✅ **Gestion des tournées** (démarrer/arrêter)
- ✅ **Enregistrement des livraisons**
- ✅ **Gestion des clients**
- ✅ **Statistiques personnalisées**
- ✅ **Mode hors ligne** avec synchronisation

## 🔧 Règles de validation

### Format du téléphone
- **Obligatoire :** Format togolais `+228XXXXXXXX`
- **Préfixes valides :** 70, 79, 90, 91, 92, 93, 96, 97, 98, 99
- **Exemples valides :**
  - `+22870123456`
  - `+22890234567`
  - `+22891345678`

### Mot de passe
- **Minimum :** 8 caractères
- **Requis :** Au moins 3 des éléments suivants :
  - Majuscule (A-Z)
  - Minuscule (a-z)
  - Chiffre (0-9)
  - Caractère spécial (!@#$%^&*...)
- **Interdit :** Mots de passe communs (password, 123456, etc.)

### Email
- **Format :** adresse@domaine.com
- **Recommandé :** utiliser le domaine @essivi.com
- **Unique :** Chaque agent doit avoir un email unique

## 🧪 Test d'un nouvel agent

### 1. Validation automatique

Utilisez le script de test :
```bash
cd Esssivi_Api-main
python test_multi_agents_mobile.py
```

### 2. Test manuel

1. **Validation des identifiants :**
   ```bash
   curl -X POST http://192.168.86.24:5000/api/mobile/validate-agent \
        -H "Content-Type: application/json" \
        -d '{"phone": "+228XXXXXXXX"}'
   ```

2. **Test de connexion :**
   ```bash
   curl -X POST http://192.168.86.24:5000/api/auth/login \
        -H "Content-Type: application/json" \
        -d '{"phone": "+228XXXXXXXX", "password": "MotDePasse"}'
   ```

### 3. Test depuis l'application mobile

1. **Ouvrez l'application mobile**
2. **Entrez les identifiants de l'agent**
3. **Vérifiez le code OTP** (affiché dans les logs de l'API en mode debug)
4. **Testez les fonctionnalités de base**

## 📊 Surveillance des agents

### Vérifier tous les utilisateurs
```bash
cd Esssivi_Api-main
python check_users.py
```

### Logs de l'API
Surveillez les logs de l'API pour :
- Tentatives de connexion
- Erreurs d'authentification
- Activité des agents

### Statistiques
- Connexions par jour
- Agents actifs
- Livraisons effectuées

## 🆘 Dépannage

### Agent ne peut pas se connecter

1. **Vérifiez les identifiants**
   - Format du téléphone correct ?
   - Mot de passe correct ?
   - Compte actif et vérifié ?

2. **Vérifiez l'API**
   - API démarrée ?
   - Routes mobiles accessibles ?
   - Pas d'erreurs dans les logs ?

3. **Vérifiez l'application mobile**
   - URL de l'API correcte ?
   - Connexion réseau OK ?
   - Version de l'application à jour ?

### Erreurs courantes

| Erreur | Cause | Solution |
|--------|-------|----------|
| "Agent non trouvé" | Téléphone incorrect | Vérifier le numéro |
| "Identifiants invalides" | Mot de passe incorrect | Réinitialiser le mot de passe |
| "Compte désactivé" | Agent désactivé | Réactiver le compte |
| "Préfixe non valide" | Format téléphone incorrect | Utiliser un préfixe togolais valide |

## 📞 Support

**Administrateur système :** Super Admin  
**Téléphone :** +22879461404  
**Email :** admin@essivi.com

---

**Dernière mise à jour :** 24 janvier 2026  
**Version :** 1.0