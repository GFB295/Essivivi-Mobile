#!/usr/bin/env python3
"""
Script de démarrage automatique pour l'application mobile ESSIVI
"""

import subprocess
import sys
import os
import time
import threading
import requests

def check_flutter_installation():
    """Vérifie que Flutter est installé"""
    print("🔍 Vérification de l'installation Flutter...")
    
    try:
        result = subprocess.run(['flutter', '--version'], 
                              capture_output=True, text=True, timeout=10)
        if result.returncode == 0:
            version_line = result.stdout.split('\n')[0]
            print(f"   ✅ {version_line}")
            return True
        else:
            print("   ❌ Flutter non accessible")
            return False
    except FileNotFoundError:
        print("   ❌ Flutter non installé ou non dans le PATH")
        return False
    except subprocess.TimeoutExpired:
        print("   ❌ Timeout lors de la vérification Flutter")
        return False
    except Exception as e:
        print(f"   ❌ Erreur: {str(e)}")
        return False

def check_flutter_doctor():
    """Vérifie l'état de l'environnement Flutter"""
    print("🏥 Vérification de l'environnement Flutter...")
    
    try:
        result = subprocess.run(['flutter', 'doctor'], 
                              capture_output=True, text=True, timeout=30)
        
        output = result.stdout
        
        # Analyser la sortie
        if "[✓]" in output:
            checkmarks = output.count("[✓]")
            print(f"   ✅ {checkmarks} composants OK")
        
        if "[✗]" in output:
            errors = output.count("[✗]")
            print(f"   ❌ {errors} problèmes détectés")
            
        if "[!]" in output:
            warnings = output.count("[!]")
            print(f"   ⚠️ {warnings} avertissements")
        
        # Vérifier les éléments critiques
        critical_ok = True
        if "Flutter" not in output or "[✓] Flutter" not in output:
            print("   ❌ Flutter SDK non configuré correctement")
            critical_ok = False
            
        if "Android toolchain" in output and "[✓] Android toolchain" not in output:
            print("   ⚠️ Android toolchain non configuré (OK si vous utilisez iOS)")
        
        return critical_ok
        
    except Exception as e:
        print(f"   ❌ Erreur flutter doctor: {str(e)}")
        return False

def get_available_devices():
    """Liste les appareils disponibles"""
    print("📱 Recherche des appareils disponibles...")
    
    try:
        result = subprocess.run(['flutter', 'devices'], 
                              capture_output=True, text=True, timeout=15)
        
        if result.returncode == 0:
            output = result.stdout
            lines = output.split('\n')
            
            devices = []
            for line in lines:
                if '•' in line and 'connected device' not in line.lower():
                    # Extraire les informations de l'appareil
                    parts = line.split('•')
                    if len(parts) >= 3:
                        name = parts[0].strip()
                        device_id = parts[1].strip()
                        platform = parts[2].strip()
                        devices.append({
                            'name': name,
                            'id': device_id,
                            'platform': platform
                        })
            
            if devices:
                print(f"   ✅ {len(devices)} appareil(s) trouvé(s):")
                for i, device in enumerate(devices, 1):
                    print(f"      {i}. {device['name']} ({device['platform']})")
                return devices
            else:
                print("   ❌ Aucun appareil détecté")
                return []
        else:
            print("   ❌ Erreur lors de la détection des appareils")
            return []
            
    except Exception as e:
        print(f"   ❌ Erreur: {str(e)}")
        return []

def check_api_status():
    """Vérifie que l'API est accessible"""
    print("🌐 Vérification de l'API ESSIVI...")
    
    api_urls = [
        "http://192.168.86.24:5000/api",
        "http://localhost:5000/api"
    ]
    
    for url in api_urls:
        try:
            response = requests.get(f"{url}/mobile/version", timeout=5)
            if response.status_code == 200:
                data = response.json()
                print(f"   ✅ API accessible sur {url}")
                print(f"   📊 Version: {data.get('api_version')}")
                return url
        except:
            continue
    
    print("   ❌ API non accessible")
    print("   💡 Démarrez l'API avec: cd ../Esssivi_Api-main && python run.py")
    return None

def install_dependencies():
    """Installe les dépendances Flutter"""
    print("📦 Installation des dépendances...")
    
    try:
        # Changer vers le dossier de l'application
        app_dir = "essivi_agent_app"
        if not os.path.exists(app_dir):
            print(f"   ❌ Dossier {app_dir} non trouvé")
            return False
        
        os.chdir(app_dir)
        
        # Installer les dépendances
        result = subprocess.run(['flutter', 'pub', 'get'], 
                              capture_output=True, text=True, timeout=60)
        
        if result.returncode == 0:
            print("   ✅ Dépendances installées")
            return True
        else:
            print(f"   ❌ Erreur installation: {result.stderr}")
            return False
            
    except Exception as e:
        print(f"   ❌ Erreur: {str(e)}")
        return False

def choose_device(devices):
    """Permet à l'utilisateur de choisir un appareil"""
    if not devices:
        return None
    
    if len(devices) == 1:
        device = devices[0]
        print(f"📱 Utilisation de l'appareil: {device['name']}")
        return device
    
    print("\n📱 Choisissez un appareil:")
    for i, device in enumerate(devices, 1):
        print(f"   {i}. {device['name']} ({device['platform']})")
    
    while True:
        try:
            choice = input("\nEntrez le numéro de l'appareil (ou 'q' pour quitter): ").strip()
            
            if choice.lower() == 'q':
                return None
            
            choice_num = int(choice)
            if 1 <= choice_num <= len(devices):
                return devices[choice_num - 1]
            else:
                print("❌ Numéro invalide")
        except ValueError:
            print("❌ Veuillez entrer un numéro valide")

def start_flutter_app(device=None):
    """Démarre l'application Flutter"""
    print("🚀 Démarrage de l'application mobile...")
    
    try:
        cmd = ['flutter', 'run']
        
        if device:
            cmd.extend(['-d', device['id']])
        
        print(f"   💻 Commande: {' '.join(cmd)}")
        print("   ⏳ Démarrage en cours... (Cela peut prendre quelques minutes)")
        print("   📱 L'application va s'ouvrir sur l'appareil sélectionné")
        print("\n" + "="*60)
        print("🎯 INSTRUCTIONS DE TEST:")
        print("1. Attendez que l'application se lance")
        print("2. Utilisez ces identifiants pour tester:")
        print("   📱 Téléphone: +22870123456")
        print("   🔑 Mot de passe: Marco2025!")
        print("3. Le code OTP s'affichera dans les logs de l'API")
        print("="*60)
        
        # Lancer Flutter en mode interactif
        subprocess.run(cmd)
        
    except KeyboardInterrupt:
        print("\n\n⏹️ Arrêt de l'application demandé par l'utilisateur")
    except Exception as e:
        print(f"\n❌ Erreur lors du démarrage: {str(e)}")

def show_startup_info():
    """Affiche les informations de démarrage"""
    print("🚀 DÉMARRAGE APPLICATION MOBILE ESSIVI")
    print("=" * 50)
    print("📱 Application: ESSIVI Agent")
    print("🎯 Objectif: Tester la connexion des agents")
    print("⏱️ Temps estimé: 2-5 minutes")
    print("=" * 50)

def main():
    """Fonction principale"""
    show_startup_info()
    
    # Vérifications préliminaires
    if not check_flutter_installation():
        print("\n❌ Flutter n'est pas installé ou configuré correctement")
        print("💡 Installez Flutter: https://flutter.dev/docs/get-started/install")
        return False
    
    if not check_flutter_doctor():
        print("\n⚠️ Problèmes détectés avec l'environnement Flutter")
        print("💡 Exécutez 'flutter doctor' pour plus de détails")
        
        continue_anyway = input("Continuer quand même ? (o/N): ").strip().lower()
        if continue_anyway not in ['o', 'oui', 'y', 'yes']:
            return False
    
    # Vérifier l'API
    api_url = check_api_status()
    if not api_url:
        start_api = input("Voulez-vous que je vous aide à démarrer l'API ? (o/N): ").strip().lower()
        if start_api in ['o', 'oui', 'y', 'yes']:
            print("\n💡 Pour démarrer l'API, ouvrez un nouveau terminal et exécutez:")
            print("cd ../Esssivi_Api-main")
            print("python run.py")
            print("\nPuis relancez ce script.")
            return False
    
    # Installer les dépendances
    if not install_dependencies():
        print("\n❌ Impossible d'installer les dépendances")
        return False
    
    # Détecter les appareils
    devices = get_available_devices()
    if not devices:
        print("\n❌ Aucun appareil détecté")
        print("💡 Solutions:")
        print("   - Démarrez un émulateur Android")
        print("   - Connectez un appareil physique en USB")
        print("   - Ouvrez le simulateur iOS (Mac)")
        return False
    
    # Choisir l'appareil
    selected_device = choose_device(devices)
    if not selected_device:
        print("\n❌ Aucun appareil sélectionné")
        return False
    
    # Démarrer l'application
    start_flutter_app(selected_device)
    
    return True

if __name__ == "__main__":
    try:
        success = main()
        if success:
            print("\n🎉 Application démarrée avec succès!")
        else:
            print("\n❌ Échec du démarrage de l'application")
        sys.exit(0 if success else 1)
    except KeyboardInterrupt:
        print("\n\n⏹️ Démarrage interrompu par l'utilisateur")
        sys.exit(1)
    except Exception as e:
        print(f"\n❌ Erreur inattendue: {str(e)}")
        sys.exit(1)