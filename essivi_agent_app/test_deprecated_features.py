#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Script de test pour vérifier l'absence de fonctionnalités dépréciées
dans l'application Flutter ESSIVI Agent
"""

import os
import re
import subprocess
import sys
from pathlib import Path
from typing import List, Dict, Tuple

class DeprecatedFeatureChecker:
    """Vérificateur de fonctionnalités dépréciées Flutter"""
    
    def __init__(self, project_path: str):
        self.project_path = Path(project_path)
        self.errors = []
        self.warnings = []
        self.fixed_files = []
        
        # ✅ Patterns de fonctionnalités dépréciées à détecter
        self.deprecated_patterns = {
            'dio_interceptors': {
                'pattern': r'InterceptorsWrapper\s*\(',
                'message': 'InterceptorsWrapper est déprécié, utilisez QueuedInterceptorsWrapper',
                'severity': 'error'
            },
            'flutter_secure_storage_basic': {
                'pattern': r'FlutterSecureStorage\(\s*\)',
                'message': 'Configuration basique de FlutterSecureStorage, ajoutez WebOptions pour Flutter Web',
                'severity': 'warning'
            },
            'dio_error_old': {
                'pattern': r'DioError',
                'message': 'DioError est déprécié, utilisez DioException',
                'severity': 'error'
            },
            'datetime_utcnow': {
                'pattern': r'DateTime\.now\(\)\.toUtc\(\)',
                'message': 'Utilisez DateTime.now(timezone.utc) pour plus de clarté',
                'severity': 'warning'
            },
            'old_material_buttons': {
                'pattern': r'RaisedButton|FlatButton|OutlineButton',
                'message': 'Boutons Material dépréciés, utilisez ElevatedButton, TextButton, OutlinedButton',
                'severity': 'warning'
            }
        }
        
        # ✅ Patterns de bonnes pratiques à vérifier
        self.good_patterns = {
            'queued_interceptors': r'QueuedInterceptorsWrapper',
            'dio_exception': r'DioException',
            'secure_storage_web': r'WebOptions',
            'modern_buttons': r'ElevatedButton|TextButton|OutlinedButton'
        }

    def check_file(self, file_path: Path) -> List[Dict]:
        """Vérifie un fichier pour les fonctionnalités dépréciées"""
        issues = []
        
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
                lines = content.split('\n')
                
            for line_num, line in enumerate(lines, 1):
                for pattern_name, pattern_info in self.deprecated_patterns.items():
                    if re.search(pattern_info['pattern'], line):
                        issues.append({
                            'file': str(file_path.relative_to(self.project_path)),
                            'line': line_num,
                            'pattern': pattern_name,
                            'message': pattern_info['message'],
                            'severity': pattern_info['severity'],
                            'code': line.strip()
                        })
                        
        except Exception as e:
            print(f"❌ Erreur lecture fichier {file_path}: {e}")
            
        return issues

    def check_dart_files(self) -> List[Dict]:
        """Vérifie tous les fichiers Dart du projet"""
        all_issues = []
        dart_files = list(self.project_path.rglob('*.dart'))
        
        print(f"🔍 Vérification de {len(dart_files)} fichiers Dart...")
        
        for dart_file in dart_files:
            # Ignorer les fichiers générés et de test
            if any(skip in str(dart_file) for skip in ['.dart_tool', 'build', '.g.dart', '.freezed.dart']):
                continue
                
            issues = self.check_file(dart_file)
            all_issues.extend(issues)
            
        return all_issues

    def check_pubspec(self) -> List[Dict]:
        """Vérifie le fichier pubspec.yaml pour les dépendances obsolètes"""
        issues = []
        pubspec_path = self.project_path / 'pubspec.yaml'
        
        if not pubspec_path.exists():
            return [{'message': 'pubspec.yaml non trouvé', 'severity': 'error'}]
            
        try:
            with open(pubspec_path, 'r', encoding='utf-8') as f:
                content = f.read()
                
            # Vérifier les versions de dépendances
            deprecated_deps = {
                'dio: ^4': 'Dio 4.x est obsolète, utilisez dio: ^5.4.3+1',
                'flutter_secure_storage: ^8': 'flutter_secure_storage 8.x manque WebOptions, utilisez ^9.2.2'
            }
            
            for dep_pattern, message in deprecated_deps.items():
                if re.search(dep_pattern.replace('^', r'\^'), content):
                    issues.append({
                        'file': 'pubspec.yaml',
                        'message': message,
                        'severity': 'warning'
                    })
                    
        except Exception as e:
            issues.append({
                'file': 'pubspec.yaml',
                'message': f'Erreur lecture pubspec: {e}',
                'severity': 'error'
            })
            
        return issues

    def check_good_practices(self) -> Dict[str, int]:
        """Vérifie la présence de bonnes pratiques"""
        good_practices_count = {}
        dart_files = list(self.project_path.rglob('*.dart'))
        
        for pattern_name, pattern in self.good_patterns.items():
            count = 0
            for dart_file in dart_files:
                if any(skip in str(dart_file) for skip in ['.dart_tool', 'build']):
                    continue
                    
                try:
                    with open(dart_file, 'r', encoding='utf-8') as f:
                        content = f.read()
                        count += len(re.findall(pattern, content))
                except:
                    continue
                    
            good_practices_count[pattern_name] = count
            
        return good_practices_count

    def run_flutter_analyze(self) -> Tuple[bool, str]:
        """Exécute flutter analyze pour détecter les warnings"""
        try:
            result = subprocess.run(
                ['flutter', 'analyze'],
                cwd=self.project_path,
                capture_output=True,
                text=True,
                timeout=60
            )
            
            return result.returncode == 0, result.stdout + result.stderr
            
        except subprocess.TimeoutExpired:
            return False, "Timeout lors de l'analyse Flutter"
        except FileNotFoundError:
            return False, "Flutter CLI non trouvé"
        except Exception as e:
            return False, f"Erreur analyse Flutter: {e}"

    def generate_report(self, issues: List[Dict], good_practices: Dict[str, int], 
                       flutter_analysis: Tuple[bool, str]) -> str:
        """Génère un rapport détaillé"""
        report = []
        report.append("=" * 80)
        report.append("🔍 RAPPORT DE VÉRIFICATION DES FONCTIONNALITÉS DÉPRÉCIÉES")
        report.append("=" * 80)
        report.append("")
        
        # Résumé
        errors = [i for i in issues if i.get('severity') == 'error']
        warnings = [i for i in issues if i.get('severity') == 'warning']
        
        report.append(f"📊 RÉSUMÉ:")
        report.append(f"   • Erreurs critiques: {len(errors)}")
        report.append(f"   • Avertissements: {len(warnings)}")
        report.append(f"   • Total problèmes: {len(issues)}")
        report.append("")
        
        # Détail des problèmes
        if issues:
            report.append("❌ PROBLÈMES DÉTECTÉS:")
            report.append("-" * 40)
            
            for issue in issues:
                severity_icon = "🔴" if issue.get('severity') == 'error' else "🟡"
                report.append(f"{severity_icon} {issue.get('file', 'N/A')}")
                if 'line' in issue:
                    report.append(f"   Ligne {issue['line']}: {issue.get('code', '')}")
                report.append(f"   {issue['message']}")
                report.append("")
        else:
            report.append("✅ AUCUN PROBLÈME DÉTECTÉ!")
            report.append("")
        
        # Bonnes pratiques
        report.append("✅ BONNES PRATIQUES DÉTECTÉES:")
        report.append("-" * 40)
        for practice, count in good_practices.items():
            status = "✅" if count > 0 else "❌"
            report.append(f"{status} {practice}: {count} occurrences")
        report.append("")
        
        # Analyse Flutter
        flutter_success, flutter_output = flutter_analysis
        report.append("🔧 ANALYSE FLUTTER:")
        report.append("-" * 40)
        if flutter_success:
            report.append("✅ Aucun problème détecté par flutter analyze")
        else:
            report.append("❌ Problèmes détectés par flutter analyze:")
            report.append(flutter_output[:1000] + "..." if len(flutter_output) > 1000 else flutter_output)
        report.append("")
        
        # Recommandations
        report.append("💡 RECOMMANDATIONS:")
        report.append("-" * 40)
        if errors:
            report.append("1. Corrigez d'abord les erreurs critiques")
            report.append("2. Utilisez les fichiers *_fixed.dart fournis")
        if warnings:
            report.append("3. Traitez les avertissements pour améliorer la compatibilité")
        if good_practices['queued_interceptors'] == 0:
            report.append("4. Implémentez QueuedInterceptorsWrapper pour Dio")
        if good_practices['secure_storage_web'] == 0:
            report.append("5. Ajoutez WebOptions à FlutterSecureStorage")
        report.append("")
        
        return "\n".join(report)

    def run_full_check(self) -> str:
        """Exécute une vérification complète"""
        print("🚀 Démarrage de la vérification des fonctionnalités dépréciées...")
        
        # Vérifier les fichiers Dart
        dart_issues = self.check_dart_files()
        
        # Vérifier pubspec.yaml
        pubspec_issues = self.check_pubspec()
        
        # Vérifier les bonnes pratiques
        good_practices = self.check_good_practices()
        
        # Analyse Flutter
        flutter_analysis = self.run_flutter_analyze()
        
        # Combiner tous les problèmes
        all_issues = dart_issues + pubspec_issues
        
        # Générer le rapport
        report = self.generate_report(all_issues, good_practices, flutter_analysis)
        
        return report


def main():
    """Fonction principale"""
    if len(sys.argv) > 1:
        project_path = sys.argv[1]
    else:
        project_path = "."
    
    if not os.path.exists(project_path):
        print(f"❌ Chemin du projet non trouvé: {project_path}")
        sys.exit(1)
    
    checker = DeprecatedFeatureChecker(project_path)
    report = checker.run_full_check()
    
    print(report)
    
    # Sauvegarder le rapport
    report_file = Path(project_path) / "deprecated_features_report.txt"
    with open(report_file, 'w', encoding='utf-8') as f:
        f.write(report)
    
    print(f"📄 Rapport sauvegardé dans: {report_file}")
    
    # Code de sortie selon les résultats
    has_errors = "🔴" in report
    sys.exit(1 if has_errors else 0)


if __name__ == "__main__":
    main()