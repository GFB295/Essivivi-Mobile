#!/usr/bin/env python3
"""
Script pour configurer l'API mobile pour l'agent Marco Labour
"""

import socket
import subprocess
import sys
import os
import re

def get_local_ip():
    """Obtient l'adresse IP locale de la machine"""
    try:
        # Méthode 1: Connexion à un serveur externe pour obtenir l'IP locale
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except:
        try:
            # Méthode 2: Utiliser hostname
            hostname = socket.gethostname()
            ip = socket.gethostbyname(hostname)
            if ip.startswith("127."):
                return None
            return ip
        except:
            return None

def get_windows_ip():
    """Obtient l'IP Windows via ipconfig"""
    try:
        result = subprocess.run(['ipconfig'], capture_output=True, text=True, shell=True)
        output = result.stdout
        
        # Rechercher l'adresse IPv4 dans la sortie
        ip_pattern = r'Adresse IPv4[.\s]*:\s*(\d+\.\d+\.\d+\.\d+)'
        matches = re.findall(ip_pattern, output)
        
        for ip in matches:
            if not ip.startswith('127.') and not ip.startswith('169.254'):
                return ip
        
        # Fallback: rechercher toute adresse IP valide
        ip_pattern = r'(\d+\.\d+\.\d+\.\d+)'
        matches = re.findall(ip_pattern, output)
        
        for ip in matches:
            if not ip.startswith('127.') and not ip.startswith('169.254') and not ip.startswith('255.'):
                return ip
                
        return None
    except:
        return None

def update_api_service_file(ip_address):
    """Met à jour le fichier api_service.dart avec la bonne IP"""
    api_service_path = "essivi_agent_app/lib/services/api_service.dart"
    
    if not os.path.exists(api_service_path):
        print(f"❌ Fichier {api_service_path} non trouvé")
        return False
    
    try:
        # Lire le fichier
        with open(api_service_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # Remplacer l'URL de base
        old_pattern = r"static const String baseUrl = '[^']*';"
        new_url = f"static const String baseUrl = 'http://{ip_address}:5000/api';"
        
        new_content = re.sub(old_pattern, new_url, content)
        
        # Écrire le fichier modifié
        with open(api_service_path, 'w', encoding='utf-8') as f:
            f.write(new_content)
        
        print(f"✅ Fichier api_service.dart mis à jour avec l'IP: {ip_address}")
        return True
        
    except Exception as e:
        print(f"❌ Erreur lors de la mise à jour: {str(e)}")
        return False

def create_mobile_test_script(ip_address):
    """Crée un script de test pour l'application mobile"""
    test_script = f"""#!/usr/bin/env python3
\"\"\"
Script de test de connexion mobile pour l'agent Marco Labour
\"\"\"

import requests
import json

API_BASE_URL = "http://{ip_address}:5000/api"
PHONE = "+22870123456"
PASSWORD = "Marco2025!"

def test_mobile_connection():
    print("📱 Test de connexion mobile pour Marco Labour")
    print(f"🌐 API URL: {{API_BASE_URL}}")
    print()
    
    try:
        # Test 1: Santé de l'API
        print("1️⃣ Test de santé de l'API...")
        response = requests.get(f"{{API_BASE_URL}}/auth/me", timeout=10)
        if response.status_code == 401:
            print("   ✅ API accessible")
        else:
            print(f"   ⚠️ Status inattendu: {{response.status_code}}")
        
        # Test 2: Connexion
        print("2️⃣ Test de connexion...")
        login_data = {{"phone": PHONE, "password": PASSWORD}}
        response = requests.post(f"{{API_BASE_URL}}/auth/login", json=login_data, timeout=10)
        
        if response.status_code == 200:
            data = response.json()
            print("   ✅ Connexion réussie")
            
            if 'otp' in data:
                otp = data['otp']
                print(f"   🔑 OTP: {{otp}}")
                
                # Test 3: Vérification OTP
                print("3️⃣ Test de vérification OTP...")
                otp_data = {{"phone": PHONE, "otp": otp}}
                otp_response = requests.post(f"{{API_BASE_URL}}/auth/verify-login-otp", json=otp_data, timeout=10)
                
                if otp_response.status_code == 200:
                    otp_result = otp_response.json()
                    user = otp_result.get('user', {{}})
                    print("   ✅ Vérification OTP réussie")
                    print(f"   👤 Agent: {{user.get('first_name')}} {{user.get('last_name')}}")
                    print(f"   🔑 Rôle: {{user.get('role')}}")
                    
                    print()
                    print("🎉 Tous les tests sont passés!")
                    print("📱 L'agent Marco peut maintenant se connecter avec:")
                    print(f"   Téléphone: {{PHONE}}")
                    print(f"   Mot de passe: {{PASSWORD}}")
                    return True
                else:
                    print(f"   ❌ Erreur OTP: {{otp_response.json()}}")
            else:
                print("   ⚠️ OTP non exposé")
        else:
            print(f"   ❌ Erreur connexion: {{response.json()}}")
    
    except requests.exceptions.ConnectionError:
        print("❌ Impossible de se connecter à l'API")
        print("Vérifiez que:")
        print("1. L'API est démarrée (python run.py)")
        print("2. L'IP est correcte: {ip_address}")
        print("3. Le firewall autorise les connexions sur le port 5000")
    except Exception as e:
        print(f"❌ Erreur: {{str(e)}}")
    
    return False

if __name__ == "__main__":
    test_mobile_connection()
"""
    
    with open("test_mobile_marco.py", "w", encoding="utf-8") as f:
        f.write(test_script)
    
    print("✅ Script de test mobile créé: test_mobile_marco.py")

def main():
    print("🔧 Configuration de l'API mobile pour l'agent Marco Labour")
    print("=" * 60)
    
    # Obtenir l'adresse IP
    print("🔍 Recherche de l'adresse IP locale...")
    
    ip = get_local_ip()
    if not ip:
        ip = get_windows_ip()
    
    if not ip:
        print("❌ Impossible de déterminer l'adresse IP locale")
        print("Veuillez configurer manuellement l'IP dans api_service.dart")
        return
    
    print(f"📍 Adresse IP trouvée: {ip}")
    
    # Mettre à jour le fichier api_service.dart
    print("📝 Mise à jour du fichier api_service.dart...")
    if update_api_service_file(ip):
        print("✅ Configuration mise à jour avec succès")
    else:
        print("❌ Échec de la mise à jour")
        return
    
    # Créer le script de test
    print("🧪 Création du script de test...")
    create_mobile_test_script(ip)
    
    print()
    print("🎉 Configuration terminée!")
    print("=" * 40)
    print(f"📱 URL de l'API mobile: http://{ip}:5000/api")
    print("👤 Agent Marco Labour:")
    print("   Téléphone: +22870123456")
    print("   Mot de passe: Marco2025!")
    print()
    print("📋 Prochaines étapes:")
    print("1. Démarrez l'API: cd ../Esssivi_Api-main && python run.py")
    print("2. Testez la connexion: python test_mobile_marco.py")
    print("3. Lancez l'application mobile Flutter")
    print("4. Connectez-vous avec les identifiants de Marco")

if __name__ == "__main__":
    main()