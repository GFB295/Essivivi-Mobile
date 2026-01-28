#!/usr/bin/env python3
"""
Script de test de connexion mobile pour l'agent Marco Labour
"""

import requests
import json

API_BASE_URL = "http://192.168.86.24:5000/api"
PHONE = "+22870123456"
PASSWORD = "Marco2025!"

def test_mobile_connection():
    print("📱 Test de connexion mobile pour Marco Labour")
    print(f"🌐 API URL: {API_BASE_URL}")
    print()
    
    try:
        # Test 1: Santé de l'API
        print("1️⃣ Test de santé de l'API...")
        response = requests.get(f"{API_BASE_URL}/auth/me", timeout=10)
        if response.status_code == 401:
            print("   ✅ API accessible")
        else:
            print(f"   ⚠️ Status inattendu: {response.status_code}")
        
        # Test 2: Connexion
        print("2️⃣ Test de connexion...")
        login_data = {"phone": PHONE, "password": PASSWORD}
        response = requests.post(f"{API_BASE_URL}/auth/login", json=login_data, timeout=10)
        
        if response.status_code == 200:
            data = response.json()
            print("   ✅ Connexion réussie")
            
            if 'otp' in data:
                otp = data['otp']
                print(f"   🔑 OTP: {otp}")
                
                # Test 3: Vérification OTP
                print("3️⃣ Test de vérification OTP...")
                otp_data = {"phone": PHONE, "otp": otp}
                otp_response = requests.post(f"{API_BASE_URL}/auth/verify-login-otp", json=otp_data, timeout=10)
                
                if otp_response.status_code == 200:
                    otp_result = otp_response.json()
                    user = otp_result.get('user', {})
                    print("   ✅ Vérification OTP réussie")
                    print(f"   👤 Agent: {user.get('first_name')} {user.get('last_name')}")
                    print(f"   🔑 Rôle: {user.get('role')}")
                    
                    print()
                    print("🎉 Tous les tests sont passés!")
                    print("📱 L'agent Marco peut maintenant se connecter avec:")
                    print(f"   Téléphone: {PHONE}")
                    print(f"   Mot de passe: {PASSWORD}")
                    return True
                else:
                    print(f"   ❌ Erreur OTP: {otp_response.json()}")
            else:
                print("   ⚠️ OTP non exposé")
        else:
            print(f"   ❌ Erreur connexion: {response.json()}")
    
    except requests.exceptions.ConnectionError:
        print("❌ Impossible de se connecter à l'API")
        print("Vérifiez que:")
        print("1. L'API est démarrée (python run.py)")
        print("2. L'IP est correcte: 192.168.86.24")
        print("3. Le firewall autorise les connexions sur le port 5000")
    except Exception as e:
        print(f"❌ Erreur: {str(e)}")
    
    return False

if __name__ == "__main__":
    test_mobile_connection()
