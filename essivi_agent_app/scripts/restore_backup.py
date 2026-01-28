#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Script de restauration des fichiers sauvegardés avant l'application des corrections
"""

import os
import shutil
import sys
import json
from pathlib import Path
from datetime import datetime

class BackupRestorer:
    """Restaure les fichiers depuis la sauvegarde"""
    
    def __init__(self, project_path: str):
        self.project_path = Path(project_path)
        self.backup_dir = self.project_path / "backup_deprecated_fixes"
        self.restored_files = []

    def check_backup_exists(self) -> bool:
        """Vérifie si une sauvegarde existe"""
        if not self.backup_dir.exists():
            print(f"❌ Aucune sauvegarde trouvée dans: {self.backup_dir}")
            return False
        
        metadata_file = self.backup_dir / 'metadata.json'
        if not metadata_file.exists():
            print(f"❌ Métadonnées de sauvegarde manquantes: {metadata_file}")
            return False
        
        return True

    def load_backup_metadata(self) -> dict:
        """Charge les métadonnées de la sauvegarde"""
        try:
            metadata_file = self.backup_dir / 'metadata.json'
            with open(metadata_file, 'r') as f:
                return json.load(f)
        except Exception as e:
            print(f"❌ Erreur lecture métadonnées: {e}")
            return {}

    def show_backup_info(self) -> bool:
        """Affiche les informations de la sauvegarde"""
        metadata = self.load_backup_metadata()
        if not metadata:
            return False
        
        print("📦 INFORMATIONS DE LA SAUVEGARDE:")
        print("-" * 40)
        print(f"Date de création: {metadata.get('backup_date', 'Inconnue')}")
        print(f"Chemin du projet: {metadata.get('project_path', 'Inconnu')}")
        print(f"Nombre de fichiers: {len(metadata.get('files_backed_up', []))}")
        print("")
        
        print("📁 FICHIERS SAUVEGARDÉS:")
        for file_path in metadata.get('files_backed_up', []):
            backup_file = self.backup_dir / file_path
            status = "✅" if backup_file.exists() else "❌"
            print(f"   {status} {file_path}")
        
        return True

    def restore_files(self, confirm: bool = True) -> bool:
        """Restaure les fichiers depuis la sauvegarde"""
        try:
            metadata = self.load_backup_metadata()
            if not metadata:
                return False
            
            files_to_restore = metadata.get('files_backed_up', [])
            
            if confirm:
                print(f"\n⚠️  Vous êtes sur le point de restaurer {len(files_to_restore)} fichiers.")
                print("   Cela écrasera les fichiers actuels avec les versions sauvegardées.")
                response = input("   Continuer? (oui/non): ").lower().strip()
                
                if response not in ['oui', 'o', 'yes', 'y']:
                    print("❌ Restauration annulée par l'utilisateur")
                    return False
            
            print("🔄 Restauration des fichiers...")
            
            for file_path in files_to_restore:
                backup_file = self.backup_dir / file_path
                target_file = self.project_path / file_path
                
                if not backup_file.exists():
                    print(f"   ⚠️  Fichier de sauvegarde manquant: {file_path}")
                    continue
                
                # Créer le dossier parent si nécessaire
                target_file.parent.mkdir(parents=True, exist_ok=True)
                
                # Restaurer le fichier
                shutil.copy2(backup_file, target_file)
                self.restored_files.append(file_path)
                print(f"   ✅ Restauré: {file_path}")
            
            return True
            
        except Exception as e:
            print(f"❌ Erreur lors de la restauration: {e}")
            return False

    def clean_fixed_files(self) -> bool:
        """Supprime les fichiers de correction qui ne sont plus nécessaires"""
        try:
            print("🧹 Nettoyage des fichiers de correction...")
            
            fixed_files = [
                'lib/services/api_service_fixed.dart',
                'lib/providers/auth_provider_fixed.dart',
                'lib/screens/login_screen_fixed.dart',
                'lib/main_fixed.dart',
                'pubspec_fixed.yaml',
            ]
            
            for file_path in fixed_files:
                full_path = self.project_path / file_path
                if full_path.exists():
                    full_path.unlink()
                    print(f"   ✅ Supprimé: {file_path}")
            
            return True
            
        except Exception as e:
            print(f"❌ Erreur nettoyage: {e}")
            return False

    def run_flutter_commands(self) -> bool:
        """Exécute les commandes Flutter après restauration"""
        try:
            print("🔧 Exécution des commandes Flutter...")
            
            import subprocess
            
            commands = [
                ['flutter', 'clean'],
                ['flutter', 'pub', 'get'],
            ]
            
            for cmd in commands:
                print(f"   Exécution: {' '.join(cmd)}")
                result = subprocess.run(
                    cmd,
                    cwd=self.project_path,
                    capture_output=True,
                    text=True,
                    timeout=120
                )
                
                if result.returncode == 0:
                    print(f"   ✅ Succès: {' '.join(cmd)}")
                else:
                    print(f"   ⚠️  Erreur: {' '.join(cmd)}")
                    print(f"      {result.stderr}")
            
            return True
            
        except Exception as e:
            print(f"❌ Erreur commandes Flutter: {e}")
            return False

    def generate_restore_summary(self) -> str:
        """Génère un résumé de la restauration"""
        summary = []
        summary.append("=" * 60)
        summary.append("🔄 RÉSUMÉ DE LA RESTAURATION")
        summary.append("=" * 60)
        summary.append(f"Date: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
        summary.append(f"Projet: {self.project_path}")
        summary.append("")
        
        summary.append("✅ FICHIERS RESTAURÉS:")
        for file_path in self.restored_files:
            summary.append(f"   • {file_path}")
        
        summary.append("")
        summary.append("📝 NOTES:")
        summary.append("   • Les fichiers ont été restaurés à leur état d'origine")
        summary.append("   • Les corrections pour les fonctionnalités dépréciées ont été annulées")
        summary.append("   • Vous pouvez réappliquer les corrections avec: python scripts/apply_fixes.py")
        
        summary.append("")
        summary.append("🚀 PROCHAINES ÉTAPES:")
        summary.append("   1. Vérifiez que l'application fonctionne: flutter run")
        summary.append("   2. Si nécessaire, réappliquez les corrections")
        
        return "\n".join(summary)

    def restore_backup(self, confirm: bool = True) -> bool:
        """Processus complet de restauration"""
        print("🔄 Démarrage de la restauration...")
        
        # Vérifier l'existence de la sauvegarde
        if not self.check_backup_exists():
            return False
        
        # Afficher les informations de la sauvegarde
        if not self.show_backup_info():
            return False
        
        # Restaurer les fichiers
        if not self.restore_files(confirm):
            return False
        
        # Nettoyer les fichiers de correction
        if not self.clean_fixed_files():
            print("⚠️  Problème lors du nettoyage")
        
        # Exécuter les commandes Flutter
        if not self.run_flutter_commands():
            print("⚠️  Problème avec les commandes Flutter")
        
        # Générer le résumé
        summary = self.generate_restore_summary()
        print("\n" + summary)
        
        # Sauvegarder le résumé
        summary_file = self.project_path / "restore_summary.txt"
        with open(summary_file, 'w', encoding='utf-8') as f:
            f.write(summary)
        
        print(f"\n📄 Résumé sauvegardé dans: {summary_file}")
        print("🎉 Restauration terminée avec succès!")
        
        return True


def main():
    """Fonction principale"""
    if len(sys.argv) > 1:
        project_path = sys.argv[1]
    else:
        project_path = "."
    
    if not os.path.exists(project_path):
        print(f"❌ Chemin du projet non trouvé: {project_path}")
        sys.exit(1)
    
    # Vérifier si on doit confirmer
    confirm = True
    if '--no-confirm' in sys.argv:
        confirm = False
    
    restorer = BackupRestorer(project_path)
    success = restorer.restore_backup(confirm)
    
    sys.exit(0 if success else 1)


if __name__ == "__main__":
    main()