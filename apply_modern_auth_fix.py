#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Script pour appliquer les corrections d'authentification moderne ESSIVI
Remplace les fichiers obsolètes par les versions modernes corrigées
"""

import os
import shutil
import sys
from pathlib import Path

def backup_file(file_path):
    """Crée une sauvegarde du fichier original"""
    backup_path = f"{file_path}.backup"
    if os.path.exists(file_path):
        shutil.copy2(file_path, backup_path)
        print(f"✅ Sauvegarde créée: {backup_path}")
    return backup_path

def apply_fix(source_file, target_file):
    """Applique une correction en remplaçant le fichier cible"""
    if not os.path.exists(source_file):
        print(f"❌ Fichier source manquant: {source_file}")
        return False
    
    # Créer une sauvegarde
    if os.path.exists(target_file):
        backup_file(target_file)
    
    # Copier le fichier corrigé
    shutil.copy2(source_file, target_file)
    print(f"✅ Correction appliquée: {target_file}")
    return True

def main():
    """Applique toutes les corrections d'authentification moderne"""
    print("🚀 Application des corrections d'authentification moderne ESSIVI")
    print("=" * 60)
    
    # Répertoire de base
    base_dir = Path("ESSIVI-Mobile/essivi_agent_app")
    if not base_dir.exists():
        print(f"❌ Répertoire non trouvé: {base_dir}")
        sys.exit(1)
    
    # Liste des corrections à appliquer
    fixes = [
        {
            'source': base_dir / 'lib/services/api_service_fixed.dart',
            'target': base_dir / 'lib/services/api_service.dart',
            'description': 'Service API moderne avec Dio QueuedInterceptorsWrapper'
        },
        {
            'source': base_dir / 'lib/providers/auth_provider_fixed.dart',
            'target': base_dir / 'lib/providers/auth_provider.dart',
            'description': 'Provider d\'authentification moderne sans OTP'
        },
        {
            'source': base_dir / 'lib/screens/login_screen_fixed.dart',
            'target': base_dir / 'lib/screens/login_screen.dart',
            'description': 'Écran de connexion moderne avec gestion des erreurs'
        },
        {
            'source': base_dir / 'lib/main_fixed.dart',
            'target': base_dir / 'lib/main.dart',
            'description': 'Application principale avec initialisation moderne'
        }
    ]
    
    success_count = 0
    total_fixes = len(fixes)
    
    for fix in fixes:
        print(f"\n📝 {fix['description']}")
        if apply_fix(str(fix['source']), str(fix['target'])):
            success_count += 1
        else:
            print(f"❌ Échec de l'application de la correction")
    
    print("\n" + "=" * 60)
    print(f"📊 Résultat: {success_count}/{total_fixes} corrections appliquées")
    
    if success_count == total_fixes:
        print("🎉 Toutes les corrections ont été appliquées avec succès!")
        print("\n📋 Prochaines étapes:")
        print("1. Redémarrer l'application Flutter")
        print("2. Tester la connexion avec un agent existant")
        print("3. Vérifier le changement de mot de passe obligatoire")
        print("\n🔧 Commandes utiles:")
        print("cd ESSIVI-Mobile/essivi_agent_app")
        print("flutter clean && flutter pub get")
        print("flutter run")
    else:
        print("⚠️  Certaines corrections ont échoué. Vérifiez les fichiers manquants.")
        return 1
    
    return 0

if __name__ == "__main__":
    sys.exit(main())