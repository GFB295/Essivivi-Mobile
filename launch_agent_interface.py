#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Lanceur de l'interface agent mobile ESSIVI
"""

import os
import sys
import webbrowser
import requests
import time
from datetime import datetime

def print_agent_banner():
    """Affiche la bannière de l'interface agent"""
    print("=" * 60)
    print("📱 INTERFACE AGENT MOBILE ESSIVI-SARL")
    print("=" * 60)
    print(f"📅 Date: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print("👨‍💼 Interface: Agent de livraison")
    print("🎯 Objectif: Test et utilisation mobile")
    print("=" * 60)

def check_api_status():
    """Vérifie que l'API est accessible"""
    print("\n🔍 Vérification de l'API...")
    try:
        response = requests.get("http://localhost:5000/api/mobile/version", timeout=5)
        if response.status_code == 200:
            data = response.json()
            print(f"✅ API opérationnelle (v{data.get('api_version')})")
            return True
        else:
            print("❌ API non accessible")
            return False
    except Exception as e:
        print(f"❌ Erreur API: {e}")
        print("💡 Assurez-vous que l'API est démarrée:")
        print("   cd Esssivi_Api-main && python run.py")
        return False

def show_agent_credentials():
    """Affiche les identifiants des agents"""
    print("\n👥 AGENTS DISPONIBLES POUR TEST:")
    print("-" * 40)
    print("1. 👨‍💼 Marco Labour (Agent principal)")
    print("   📱 Téléphone: +22870123456")
    print("   🔑 Mot de passe: Marco2025!")
    print("   🆔 Code employé: AG001")
    print()
    print("2. 👨‍💼 Jean Dupont")
    print("   📱 Téléphone: +22870234567")
    print("   🔑 Mot de passe: Jean2025!")
    print("   🆔 Code employé: AG002")
    print()
    print("3. 👩‍💼 Marie Martin")
    print("   📱 Téléphone: +22870345678")
    print("   🔑 Mot de passe: Marie2025!")
    print("   🆔 Code employé: AG003")

def show_interface_features():
    """Affiche les fonctionnalités de l'interface"""
    print("\n🚀 FONCTIONNALITÉS DISPONIBLES:")
    print("-" * 40)
    print("✅ Connexion sécurisée avec OTP")
    print("✅ Validation automatique des agents")
    print("✅ Profil agent avec statistiques")
    print("✅ Dashboard de performance")
    print("✅ Test des routes mobiles")
    print("✅ Simulation complète de l'app mobile")

def show_usage_instructions():
    """Affiche les instructions d'utilisation"""
    print("\n📋 INSTRUCTIONS D'UTILISATION:")
    print("-" * 40)
    print("1. 🖱️ Cliquez sur un agent pour sélectionner ses identifiants")
    print("2. 🔐 Cliquez sur 'Tester la connexion complète'")
    print("3. ⏳ Attendez la validation automatique")
    print("4. 🎉 Explorez les fonctionnalités disponibles")
    print()
    print("💡 CONSEILS:")
    print("   • L'OTP est généré automatiquement en mode debug")
    print("   • Tous les tests sont automatisés")
    print("   • Les erreurs sont affichées en temps réel")

def launch_agent_interface():
    """Lance l'interface agent"""
    print("\n🌐 Lancement de l'interface agent...")
    
    # Chemin vers l'interface
    interface_path = os.path.abspath("test_mobile_web.html")
    
    if not os.path.exists(interface_path):
        print("❌ Interface non trouvée")
        print(f"   Chemin recherché: {interface_path}")
        return False
    
    try:
        # Ouvrir dans le navigateur
        webbrowser.open(f"file://{interface_path}")
        print("✅ Interface agent ouverte dans le navigateur")
        return True
    except Exception as e:
        print(f"❌ Erreur ouverture: {e}")
        return False

def test_agent_connection():
    """Test rapide de connexion agent"""
    print("\n🧪 Test rapide de connexion agent Marco...")
    
    try:
        # Test de validation d'agent
        response = requests.post("http://localhost:5000/api/mobile/validate-agent", 
                               json={"phone": "+22870123456"}, timeout=5)
        
        if response.status_code == 200:
            data = response.json()
            if data.get('valid'):
                user_info = data.get('user_info', {})
                print(f"✅ Agent validé: {user_info.get('name')}")
                print(f"✅ Code employé: {user_info.get('employee_code')}")
                print(f"✅ Rôle: {user_info.get('role')}")
                return True
            else:
                print("❌ Agent non valide")
        else:
            print(f"❌ Erreur validation: {response.status_code}")
    except Exception as e:
        print(f"❌ Erreur test: {e}")
    
    return False

def main():
    """Fonction principale"""
    print_agent_banner()
    
    # Vérifier l'API
    if not check_api_status():
        return
    
    # Afficher les identifiants
    show_agent_credentials()
    
    # Afficher les fonctionnalités
    show_interface_features()
    
    # Test rapide
    test_agent_connection()
    
    # Afficher les instructions
    show_usage_instructions()
    
    # Lancer l'interface
    if launch_agent_interface():
        print("\n" + "=" * 60)
        print("🎉 INTERFACE AGENT LANCÉE AVEC SUCCÈS !")
        print("📱 Utilisez Marco Labour (+22870123456) pour commencer")
        print("=" * 60)
    else:
        print("\n❌ Échec du lancement de l'interface")

if __name__ == "__main__":
    main()