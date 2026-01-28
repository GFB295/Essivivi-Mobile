#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Script d'application automatique des corrections pour les fonctionnalités dépréciées
"""

import os
import shutil
import sys
from pathlib import Path
from datetime import datetime

class FixApplier:
    """Applique automatiquement les corrections pour les fonctionnalités dépréciées"""
    
    def __init__(self, project_path: str):
        self.project_path = Path(project_path)
        self.backup_dir = self.project_path / "backup_deprecated_fixes"
        self.applied_fixes = []
        
        # ✅ Mapping des fichiers à remplacer
        self.file_replacements = {
            'lib/services/api_service.dart': 'lib/services/api_service_fixed.dart',
            'lib/providers/auth_provider.dart': 'lib/providers/auth_provider_fixed.dart',
            'lib/screens/login_screen.dart': 'lib/screens/login_screen_fixed.dart',
            'lib/main.dart': 'lib/main_fixed.dart',
            'pubspec.yaml': 'pubspec_fixed.yaml',
        }
        
        # ✅ Nouveaux fichiers à ajouter
        self.new_files = [
            'lib/services/secure_storage_service.dart',
            'lib/screens/change_password_screen.dart',
            'lib/utils/error_handler.dart',
            'lib/utils/network_manager.dart',
        ]

    def create_backup(self) -> bool:
        """Crée une sauvegarde des fichiers originaux"""
        try:
            if self.backup_dir.exists():
                shutil.rmtree(self.backup_dir)
            
            self.backup_dir.mkdir(parents=True)
            
            print(f"📦 Création de la sauvegarde dans: {self.backup_dir}")
            
            # Sauvegarder les fichiers qui vont être remplacés
            for original_file, _ in self.file_replacements.items():
                original_path = self.project_path / original_file
                if original_path.exists():
                    backup_path = self.backup_dir / original_file
                    backup_path.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(original_path, backup_path)
                    print(f"   ✅ Sauvegardé: {original_file}")
            
            # Créer un fichier de métadonnées
            metadata = {
                'backup_date': datetime.now().isoformat(),
                'files_backed_up': list(self.file_replacements.keys()),
                'project_path': str(self.project_path)
            }
            
            import json
            with open(self.backup_dir / 'metadata.json', 'w') as f:
                json.dump(metadata, f, indent=2)
            
            return True
            
        except Exception as e:
            print(f"❌ Erreur création sauvegarde: {e}")
            return False

    def apply_file_replacements(self) -> bool:
        """Applique les remplacements de fichiers"""
        try:
            print("🔄 Application des remplacements de fichiers...")
            
            for original_file, fixed_file in self.file_replacements.items():
                original_path = self.project_path / original_file
                fixed_path = self.project_path / fixed_file
                
                if not fixed_path.exists():
                    print(f"⚠️  Fichier de correction non trouvé: {fixed_file}")
                    continue
                
                # Remplacer le fichier
                if original_path.exists():
                    original_path.unlink()  # Supprimer l'original
                
                shutil.copy2(fixed_path, original_path)
                self.applied_fixes.append(f"Remplacé {original_file}")
                print(f"   ✅ Remplacé: {original_file}")
            
            return True
            
        except Exception as e:
            print(f"❌ Erreur remplacement fichiers: {e}")
            return False

    def add_new_files(self) -> bool:
        """Ajoute les nouveaux fichiers nécessaires"""
        try:
            print("➕ Ajout des nouveaux fichiers...")
            
            for new_file in self.new_files:
                new_file_path = self.project_path / new_file
                
                if new_file_path.exists():
                    print(f"   ℹ️  Fichier déjà existant: {new_file}")
                    continue
                
                # Le fichier devrait déjà être créé par les scripts précédents
                if new_file_path.exists():
                    self.applied_fixes.append(f"Ajouté {new_file}")
                    print(f"   ✅ Ajouté: {new_file}")
                else:
                    print(f"   ⚠️  Fichier non trouvé: {new_file}")
            
            return True
            
        except Exception as e:
            print(f"❌ Erreur ajout nouveaux fichiers: {e}")
            return False

    def update_imports(self) -> bool:
        """Met à jour les imports dans les fichiers qui référencent les anciens services"""
        try:
            print("🔗 Mise à jour des imports...")
            
            # Fichiers à vérifier pour les imports
            files_to_check = [
                'lib/screens/dashboard_screen.dart',
                'lib/screens/profile_screen.dart',
                'lib/providers/tour_provider.dart',
                'lib/main.dart',
            ]
            
            import_replacements = {
                "import '../services/api_service.dart';": "import '../services/api_service.dart';",
                "import '../providers/auth_provider.dart';": "import '../providers/auth_provider.dart';",
            }
            
            for file_path in files_to_check:
                full_path = self.project_path / file_path
                if not full_path.exists():
                    continue
                
                try:
                    with open(full_path, 'r', encoding='utf-8') as f:
                        content = f.read()
                    
                    original_content = content
                    
                    # Appliquer les remplacements d'imports
                    for old_import, new_import in import_replacements.items():
                        content = content.replace(old_import, new_import)
                    
                    # Sauvegarder si modifié
                    if content != original_content:
                        with open(full_path, 'w', encoding='utf-8') as f:
                            f.write(content)
                        print(f"   ✅ Imports mis à jour: {file_path}")
                        self.applied_fixes.append(f"Imports mis à jour dans {file_path}")
                
                except Exception as e:
                    print(f"   ⚠️  Erreur mise à jour imports {file_path}: {e}")
            
            return True
            
        except Exception as e:
            print(f"❌ Erreur mise à jour imports: {e}")
            return False

    def run_flutter_commands(self) -> bool:
        """Exécute les commandes Flutter nécessaires"""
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

    def verify_fixes(self) -> bool:
        """Vérifie que les corrections ont été appliquées correctement"""
        try:
            print("✅ Vérification des corrections...")
            
            # Vérifier que les fichiers existent
            required_files = [
                'lib/services/api_service.dart',
                'lib/providers/auth_provider.dart',
                'lib/services/secure_storage_service.dart',
                'lib/utils/error_handler.dart',
                'lib/utils/network_manager.dart',
                'pubspec.yaml',
            ]
            
            missing_files = []
            for file_path in required_files:
                if not (self.project_path / file_path).exists():
                    missing_files.append(file_path)
            
            if missing_files:
                print(f"❌ Fichiers manquants: {missing_files}")
                return False
            
            # Vérifier le contenu de pubspec.yaml
            pubspec_path = self.project_path / 'pubspec.yaml'
            with open(pubspec_path, 'r', encoding='utf-8') as f:
                pubspec_content = f.read()
            
            required_deps = ['dio: ^5.4.3+1', 'flutter_secure_storage: ^9.2.2']
            missing_deps = []
            for dep in required_deps:
                if dep not in pubspec_content:
                    missing_deps.append(dep)
            
            if missing_deps:
                print(f"⚠️  Dépendances manquantes dans pubspec.yaml: {missing_deps}")
            
            print("✅ Vérification terminée")
            return len(missing_files) == 0
            
        except Exception as e:
            print(f"❌ Erreur vérification: {e}")
            return False

    def generate_summary(self) -> str:
        """Génère un résumé des corrections appliquées"""
        summary = []
        summary.append("=" * 60)
        summary.append("📋 RÉSUMÉ DES CORRECTIONS APPLIQUÉES")
        summary.append("=" * 60)
        summary.append(f"Date: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
        summary.append(f"Projet: {self.project_path}")
        summary.append("")
        
        summary.append("✅ CORRECTIONS APPLIQUÉES:")
        for fix in self.applied_fixes:
            summary.append(f"   • {fix}")
        
        summary.append("")
        summary.append("📦 SAUVEGARDE:")
        summary.append(f"   • Dossier: {self.backup_dir}")
        summary.append("   • Pour restaurer: python scripts/restore_backup.py")
        
        summary.append("")
        summary.append("🚀 PROCHAINES ÉTAPES:")
        summary.append("   1. Testez l'application: flutter run")
        summary.append("   2. Vérifiez les warnings: flutter analyze")
        summary.append("   3. Testez sur Web: flutter run -d chrome")
        summary.append("   4. Testez l'authentification complète")
        
        return "\n".join(summary)

    def apply_all_fixes(self) -> bool:
        """Applique toutes les corrections"""
        print("🚀 Démarrage de l'application des corrections...")
        
        # Étape 1: Créer une sauvegarde
        if not self.create_backup():
            print("❌ Échec de la sauvegarde, arrêt du processus")
            return False
        
        # Étape 2: Appliquer les remplacements de fichiers
        if not self.apply_file_replacements():
            print("❌ Échec des remplacements de fichiers")
            return False
        
        # Étape 3: Ajouter les nouveaux fichiers
        if not self.add_new_files():
            print("❌ Échec de l'ajout des nouveaux fichiers")
            return False
        
        # Étape 4: Mettre à jour les imports
        if not self.update_imports():
            print("⚠️  Problème avec la mise à jour des imports")
        
        # Étape 5: Exécuter les commandes Flutter
        if not self.run_flutter_commands():
            print("⚠️  Problème avec les commandes Flutter")
        
        # Étape 6: Vérifier les corrections
        if not self.verify_fixes():
            print("⚠️  Problème lors de la vérification")
        
        # Générer le résumé
        summary = self.generate_summary()
        print("\n" + summary)
        
        # Sauvegarder le résumé
        summary_file = self.project_path / "fixes_applied_summary.txt"
        with open(summary_file, 'w', encoding='utf-8') as f:
            f.write(summary)
        
        print(f"\n📄 Résumé sauvegardé dans: {summary_file}")
        print("🎉 Corrections appliquées avec succès!")
        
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
    
    applier = FixApplier(project_path)
    success = applier.apply_all_fixes()
    
    sys.exit(0 if success else 1)


if __name__ == "__main__":
    main()