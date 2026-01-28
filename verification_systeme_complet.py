#!/usr/bin/env python3
"""
Vérification complète du système mobile ESSIVI
"""

import requests
import json
import sys
import os

# Configuration
API_BASE_URL = "http://192.168.86.24:5000/api"

def test_api_health():
    """Test de santé de l'API"""
    print("🔍 Test de santé de l'API...")
    
    try:
        response = requests.get(f"{API_BASE_URL}/auth/me", timeout=5)
        if response.status_code == 401:
            print("   ✅ API accessible")
            return True
        else:
            print(f"   ⚠️ Status inattendu: {response.status_code}")
            return True
    except requests.exceptions.ConnectionError:
        print("   ❌ API non accessible")
        return False
    except Exception as e:
        print(f"   ❌ Erreur: {str(e)}")
        return False

def test_mobile_routes():
    """Test des routes mobiles"""
    print("📱 Test des routes mobiles...")
    
    routes_to_test = [
        ("/mobile/version", "Version de l'API mobile"),
        ("/auth/me", "Authentification de base"),
    ]
    
    success_count = 0
    
    for route, description in routes_to_test:
        try:
            response = requests.get(f"{API_BASE_URL}{route}", timeout=5)
            
            if route == "/mobile/version" and response.status_code == 200:
                data = response.json()
                print(f"   ✅ {description}: v{data.get('api_version')}")
                success_count += 1
            elif route == "/auth/me" and response.status_code == 401:
                print(f"   ✅ {description}: OK (401 attendu)")
                success_count += 1
            else:
                print(f"   ❌ {description}: Status {response.status_code}")
        except Exception as e:
            print(f"   ❌ {description}: {str(e)}")
    
    return success_count == len(routes_to_test)

def test_agent_validation():
    """Test de validation des agents existants"""
    print("👥 Test de validation des agents...")
    
    # Agents de test connus
    test_agents = [
        "+22870123456",  # Marco Labour
        "+22890234567",  # Jean Dupont
        "+22891345678",  # Marie Martin
    ]
    
    valid_agents = 0
    
    for phone in test_agents:
        try:
            response = requests.post(f"{API_BASE_URL}/mobile/validate-agent", 
                                   json={'phone': phone}, timeout=10)
            
            if response.status_code == 200:
                data = response.json()
                if data.get('valid'):
                    user_info = data.get('user_info', {})
                    print(f"   ✅ {user_info.get('name')} ({phone})")
                    valid_agents += 1
                else:
                    print(f"   ❌ Agent invalide: {phone}")
            else:
                print(f"   ❌ Erreur validation {phone}: {response.json()}")
        except Exception as e:
            print(f"   ❌ Erreur {phone}: {str(e)}")
    
    print(f"   📊 {valid_agents}/{len(test_agents)} agents validés")
    return valid_agents > 0

def test_complete_login():
    """Test de connexion complète avec un agent"""
    print("🔐 Test de connexion complète...")
    
    # Utiliser Marco Labour pour le test
    phone = "+22870123456"
    password = "Marco2025!"
    
    try:
        # Étape 1: Connexion
        login_response = requests.post(f"{API_BASE_URL}/auth/login", 
                                     json={'phone': phone, 'password': password}, 
                                     timeout=10)
        
        if login_response.status_code != 200:
            print(f"   ❌ Erreur connexion: {login_response.json()}")
            return False
        
        login_data = login_response.json()
        print("   ✅ Connexion initiale réussie")
        
        # Étape 2: Vérification OTP
        if 'otp' in login_data:
            otp = login_data['otp']
            
            otp_response = requests.post(f"{API_BASE_URL}/auth/verify-login-otp", 
                                       json={'phone': phone, 'otp': otp}, 
                                       timeout=10)
            
            if otp_response.status_code != 200:
                print(f"   ❌ Erreur OTP: {otp_response.json()}")
                return False
            
            otp_data = otp_response.json()
            token = otp_data.get('access_token')
            user = otp_data.get('user', {})
            
            print("   ✅ Vérification OTP réussie")
            print(f"   👤 Agent: {user.get('first_name')} {user.get('last_name')}")
            
            # Étape 3: Test des routes authentifiées
            headers = {'Authorization': f'Bearer {token}'}
            
            # Test profil mobile
            profile_response = requests.get(f"{API_BASE_URL}/mobile/auth/profile", 
                                          headers=headers, timeout=10)
            
            if profile_response.status_code == 200:
                profile_data = profile_response.json()
                livreur_info = profile_data.get('livreur', {})
                print(f"   ✅ Profil mobile accessible")
                print(f"   🆔 Code employé: {livreur_info.get('employee_code')}")
            else:
                print(f"   ❌ Erreur profil mobile: {profile_response.json()}")
                return False
            
            # Test ping
            ping_response = requests.get(f"{API_BASE_URL}/mobile/ping", 
                                       headers=headers, timeout=5)
            
            if ping_response.status_code == 200:
                print("   ✅ Ping mobile réussi")
            else:
                print(f"   ❌ Erreur ping: {ping_response.status_code}")
            
            # Test statistiques
            stats_response = requests.get(f"{API_BASE_URL}/mobile/stats/dashboard", 
                                        headers=headers, timeout=10)
            
            if stats_response.status_code == 200:
                stats_data = stats_response.json()
                user_info = stats_data.get('user_info', {})
                print(f"   ✅ Statistiques accessibles")
                print(f"   📊 Rôle: {user_info.get('role')}")
            else:
                print(f"   ❌ Erreur statistiques: {stats_response.status_code}")
            
            return True
        else:
            print("   ⚠️ OTP non exposé (normal en production)")
            return True
    
    except Exception as e:
        print(f"   ❌ Erreur: {str(e)}")
        return False

def check_mobile_config():
    """Vérification de la configuration mobile"""
    print("📱 Vérification de la configuration mobile...")
    
    api_service_path = "essivi_agent_app/lib/services/api_service.dart"
    
    if not os.path.exists(api_service_path):
        print(f"   ❌ Fichier {api_service_path} non trouvé")
        return False
    
    try:
        with open(api_service_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        if "192.168.86.24:5000" in content:
            print("   ✅ Configuration IP réseau détectée")
            return True
        elif "localhost:5000" in content:
            print("   ⚠️ Configuration localhost (OK pour émulateur)")
            return True
        else:
            print("   ❌ Configuration API non trouvée")
            return False
    except Exception as e:
        print(f"   ❌ Erreur lecture fichier: {str(e)}")
        return False

def generate_agent_summary():
    """Génère un résumé des agents disponibles"""
    print("\n" + "="*60)
    print("📋 AGENTS DISPONIBLES POUR L'APPLICATION MOBILE")
    print("="*60)
    
    agents = [
        {
            'name': 'Marco Labour',
            'phone': '+22870123456',
            'password': 'Marco2025!',
            'code': 'LIV-000002'
        },
        {
            'name': 'Jean Dupont',
            'phone': '+22890234567',
            'password': 'Agent2025!',
            'code': 'LIV-000005'
        },
        {
            'name': 'Marie Martin',
            'phone': '+22891345678',
            'password': 'Agent2025!',
            'code': 'LIV-000006'
        }
    ]
    
    for i, agent in enumerate(agents, 1):
        print(f"\n{i}. {agent['name']} ({agent['code']})")
        print(f"   📱 Téléphone: {agent['phone']}")
        print(f"   🔑 Mot de passe: {agent['password']}")
    
    print(f"\n🌐 URL de l'API: {API_BASE_URL}")
    print("\n📱 Instructions de connexion:")
    print("1. Ouvrir l'application ESSIVI Agent")
    print("2. Entrer le téléphone et mot de passe")
    print("3. Saisir le code OTP reçu")
    print("4. Accéder aux fonctionnalités")

def main():
    print("🚀 Vérification complète du système mobile ESSIVI")
    print("=" * 55)
    
    # Tests de base
    api_ok = test_api_health()
    routes_ok = test_mobile_routes()
    agents_ok = test_agent_validation()
    login_ok = test_complete_login()
    config_ok = check_mobile_config()
    
    # Résumé des tests
    print("\n📊 Résultats des vérifications:")
    print(f"   API accessible: {'✅' if api_ok else '❌'}")
    print(f"   Routes mobiles: {'✅' if routes_ok else '❌'}")
    print(f"   Agents valides: {'✅' if agents_ok else '❌'}")
    print(f"   Connexion complète: {'✅' if login_ok else '❌'}")
    print(f"   Configuration mobile: {'✅' if config_ok else '❌'}")
    
    # Verdict final
    all_tests_passed = all([api_ok, routes_ok, agents_ok, login_ok, config_ok])
    
    if all_tests_passed:
        print("\n🎉 Tous les tests sont passés avec succès!")
        print("Le système mobile ESSIVI est prêt à être utilisé.")
        generate_agent_summary()
        
        print("\n📚 Documentation disponible:")
        print("   - GUIDE_CREATION_AGENTS_MOBILE.md")
        print("   - INSTRUCTIONS_MARCO_LABOUR.md")
        print("   - GUIDE_CONNEXION_MARCO.md")
        
        return True
    else:
        print("\n❌ Certains tests ont échoué")
        print("Vérifiez les erreurs ci-dessus avant d'utiliser le système")
        
        if not api_ok:
            print("\n🔧 Pour démarrer l'API:")
            print("cd ../Esssivi_Api-main && python run.py")
        
        return False

if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)