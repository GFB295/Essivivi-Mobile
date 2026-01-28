#!/usr/bin/env python3
"""
Vérification finale pour l'agent Marco Labour
"""

import requests
import json
import sys
import os

def check_api_status():
    """Vérifie que l'API est accessible"""
    print("🔍 Vérification de l'API...")
    
    api_urls = [
        "http://192.168.86.24:5000/api",
        "http://localhost:5000/api"
    ]
    
    for url in api_urls:
        try:
            response = requests.get(f"{url}/auth/me", timeout=5)
            if response.status_code == 401:
                print(f"   ✅ API accessible sur {url}")
                return url
        except:
            continue
    
    print("   ❌ API non accessible")
    return None

def check_agent_account(api_url):
    """Vérifie le compte de l'agent Marco"""
    print("👤 Vérification du compte Marco Labour...")
    
    phone = "+22870123456"
    password = "Marco2025!"
    
    try:
        # Test de connexion
        login_data = {"phone": phone, "password": password}
        response = requests.post(f"{api_url}/auth/login", json=login_data, timeout=10)
        
        if response.status_code == 200:
            data = response.json()
            print("   ✅ Compte Marco accessible")
            print(f"   📱 Téléphone: {data.get('phone', 'N/A')}")
            print(f"   📧 Email: {data.get('email', 'N/A')}")
            
            # Test OTP si disponible
            if 'otp' in data:
                otp = data['otp']
                otp_data = {"phone": phone, "otp": otp}
                otp_response = requests.post(f"{api_url}/auth/verify-login-otp", json=otp_data, timeout=10)
                
                if otp_response.status_code == 200:
                    user_data = otp_response.json()
                    user = user_data.get('user', {})
                    print("   ✅ Authentification complète réussie")
                    print(f"   👤 Nom: {user.get('first_name')} {user.get('last_name')}")
                    print(f"   🔑 Rôle: {user.get('role')}")
                    return True
                else:
                    print(f"   ❌ Erreur OTP: {otp_response.json()}")
            else:
                print("   ⚠️ OTP non exposé (normal en production)")
                return True
        else:
            print(f"   ❌ Erreur connexion: {response.json()}")
    except Exception as e:
        print(f"   ❌ Erreur: {str(e)}")
    
    return False

def check_mobile_config():
    """Vérifie la configuration mobile"""
    print("📱 Vérification de la configuration mobile...")
    
    api_service_path = "essivi_agent_app/lib/services/api_service.dart"
    
    if not os.path.exists(api_service_path):
        print(f"   ❌ Fichier {api_service_path} non trouvé")
        return False
    
    try:
        with open(api_service_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        if "192.168.86.24:5000" in content:
            print("   ✅ Configuration IP mise à jour")
            return True
        elif "localhost:5000" in content:
            print("   ⚠️ Configuration localhost (fonctionne en émulateur)")
            return True
        else:
            print("   ❌ Configuration API non trouvée")
            return False
    except Exception as e:
        print(f"   ❌ Erreur lecture fichier: {str(e)}")
        return False

def check_flutter_setup():
    """Vérifie l'environnement Flutter"""
    print("🔧 Vérification de l'environnement Flutter...")
    
    try:
        import subprocess
        result = subprocess.run(['flutter', '--version'], capture_output=True, text=True, timeout=10)
        if result.returncode == 0:
            print("   ✅ Flutter installé")
            return True
        else:
            print("   ❌ Flutter non accessible")
            return False
    except:
        print("   ⚠️ Impossible de vérifier Flutter (normal si pas dans PATH)")
        return True  # Ne pas bloquer pour ça

def generate_summary():
    """Génère un résumé des informations"""
    print("\n" + "="*60)
    print("📋 RÉSUMÉ - AGENT MARCO LABOUR")
    print("="*60)
    print("👤 Informations de connexion:")
    print("   Nom: Marco Labour")
    print("   Code employé: LIV-000002")
    print("   Téléphone: +22870123456")
    print("   Mot de passe: Marco2025!")
    print("   Rôle: Livreur")
    print()
    print("🔧 Configuration technique:")
    print("   API URL: http://192.168.86.24:5000/api")
    print("   CORS: Configuré pour l'IP réseau")
    print("   Compte: Actif et vérifié")
    print()
    print("📱 Prochaines étapes:")
    print("1. Démarrer l'API: cd ../Esssivi_Api-main && python run.py")
    print("2. Lancer l'app mobile: flutter run")
    print("3. Se connecter avec les identifiants Marco")
    print("4. Tester les fonctionnalités de base")
    print()
    print("📚 Documentation disponible:")
    print("   - GUIDE_CONNEXION_MARCO.md")
    print("   - INSTRUCTIONS_MARCO_LABOUR.md")
    print("="*60)

def main():
    print("🚀 Vérification finale pour l'agent Marco Labour")
    print("="*50)
    
    # Vérifications
    api_url = check_api_status()
    if not api_url:
        print("\n❌ L'API n'est pas accessible. Démarrez l'API d'abord:")
        print("cd ../Esssivi_Api-main && python run.py")
        return False
    
    account_ok = check_agent_account(api_url)
    config_ok = check_mobile_config()
    flutter_ok = check_flutter_setup()
    
    print("\n📊 Résultats des vérifications:")
    print(f"   API accessible: {'✅' if api_url else '❌'}")
    print(f"   Compte Marco: {'✅' if account_ok else '❌'}")
    print(f"   Config mobile: {'✅' if config_ok else '❌'}")
    print(f"   Flutter: {'✅' if flutter_ok else '⚠️'}")
    
    if api_url and account_ok and config_ok:
        print("\n🎉 Tout est prêt! Marco peut se connecter à l'application mobile.")
        generate_summary()
        return True
    else:
        print("\n❌ Des problèmes ont été détectés. Vérifiez les erreurs ci-dessus.")
        return False

if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)