import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider_fixed.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../utils/app_theme.dart';
import 'dashboard_screen.dart';

class ChangePasswordScreen extends StatefulWidget {
  final bool isFirstLogin;
  
  const ChangePasswordScreen({
    super.key,
    this.isFirstLogin = false,
  });

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ✅ Validation du mot de passe actuel
  String? _validateCurrentPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Mot de passe actuel requis';
    }
    return null;
  }

  // ✅ Validation du nouveau mot de passe
  String? _validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nouveau mot de passe requis';
    }
    
    if (value.length < 6) {
      return 'Minimum 6 caractères';
    }
    
    if (value.length > 128) {
      return 'Maximum 128 caractères';
    }
    
    // Vérifier la complexité (optionnel)
    if (!RegExp(r'^(?=.*[a-zA-Z])(?=.*\d)').hasMatch(value)) {
      return 'Le mot de passe doit contenir au moins une lettre et un chiffre';
    }
    
    return null;
  }

  // ✅ Validation de la confirmation
  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirmation requise';
    }
    
    if (value != _newPasswordController.text) {
      return 'Les mots de passe ne correspondent pas';
    }
    
    return null;
  }

  // ✅ Gestion du changement de mot de passe
  Future<void> _handleChangePassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    try {
      final result = await authProvider.changePassword(
        _currentPasswordController.text,
        _newPasswordController.text,
        _confirmPasswordController.text,
      );
      
      if (!mounted) return;
      
      if (result.success) {
        // Changement réussi
        _showSuccessMessage(result.message);
        
        // Attendre un peu puis rediriger
        await Future.delayed(const Duration(seconds: 1));
        
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const DashboardScreen(),
            ),
          );
        }
      } else {
        // Échec du changement
        _showErrorMessage(result.message);
        
        // Si le mot de passe actuel est incorrect, le vider
        if (result.code == 'INVALID_CURRENT_PASSWORD') {
          _currentPasswordController.clear();
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorMessage('Erreur: ${e.toString()}');
      }
    }
  }

  // ✅ Messages d'information
  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  // ✅ Indicateur de force du mot de passe
  Widget _buildPasswordStrengthIndicator(String password) {
    int strength = 0;
    List<String> requirements = [];
    
    if (password.length >= 6) {
      strength++;
    } else {
      requirements.add('Au moins 6 caractères');
    }
    
    if (RegExp(r'[a-z]').hasMatch(password)) {
      strength++;
    } else {
      requirements.add('Une lettre minuscule');
    }
    
    if (RegExp(r'[A-Z]').hasMatch(password)) {
      strength++;
    } else {
      requirements.add('Une lettre majuscule');
    }
    
    if (RegExp(r'\d').hasMatch(password)) {
      strength++;
    } else {
      requirements.add('Un chiffre');
    }
    
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
      strength++;
    } else {
      requirements.add('Un caractère spécial');
    }
    
    Color strengthColor;
    String strengthText;
    
    switch (strength) {
      case 0:
      case 1:
        strengthColor = Colors.red;
        strengthText = 'Faible';
        break;
      case 2:
      case 3:
        strengthColor = Colors.orange;
        strengthText = 'Moyen';
        break;
      case 4:
        strengthColor = Colors.blue;
        strengthText = 'Fort';
        break;
      case 5:
        strengthColor = Colors.green;
        strengthText = 'Très fort';
        break;
      default:
        strengthColor = Colors.grey;
        strengthText = '';
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (password.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Force: ',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                strengthText,
                style: TextStyle(
                  fontSize: 12,
                  color: strengthColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: strength / 5,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(strengthColor),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Changer le mot de passe'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: !widget.isFirstLogin,
      ),
      body: SafeArea(
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ✅ Message d'information pour première connexion
                    if (widget.isFirstLogin) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.info, color: Colors.blue),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Pour votre sécurité, vous devez changer votre mot de passe temporaire.',
                                style: TextStyle(color: Colors.blue),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    
                    // ✅ Champ mot de passe actuel
                    CustomTextField(
                      controller: _currentPasswordController,
                      label: 'Mot de passe actuel',
                      hint: 'Entrez votre mot de passe actuel',
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscureCurrentPassword,
                      validator: _validateCurrentPassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureCurrentPassword ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureCurrentPassword = !_obscureCurrentPassword;
                          });
                        },
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // ✅ Champ nouveau mot de passe
                    CustomTextField(
                      controller: _newPasswordController,
                      label: 'Nouveau mot de passe',
                      hint: 'Entrez votre nouveau mot de passe',
                      prefixIcon: Icons.lock,
                      obscureText: _obscureNewPassword,
                      validator: _validateNewPassword,
                      onChanged: (value) {
                        setState(() {}); // Pour mettre à jour l'indicateur de force
                      },
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureNewPassword ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureNewPassword = !_obscureNewPassword;
                          });
                        },
                      ),
                    ),
                    
                    // ✅ Indicateur de force du mot de passe
                    _buildPasswordStrengthIndicator(_newPasswordController.text),
                    
                    const SizedBox(height: 16),
                    
                    // ✅ Champ confirmation mot de passe
                    CustomTextField(
                      controller: _confirmPasswordController,
                      label: 'Confirmer le nouveau mot de passe',
                      hint: 'Confirmez votre nouveau mot de passe',
                      prefixIcon: Icons.lock_reset,
                      obscureText: _obscureConfirmPassword,
                      validator: _validateConfirmPassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword ? Icons.visibility : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // ✅ Conseils de sécurité
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.security, color: Colors.green, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Conseils de sécurité',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            '• Utilisez au moins 8 caractères\n'
                            '• Mélangez lettres, chiffres et symboles\n'
                            '• Évitez les informations personnelles\n'
                            '• Ne réutilisez pas d\'anciens mots de passe',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // ✅ Bouton de changement
                    CustomButton(
                      text: 'Changer le mot de passe',
                      onPressed: authProvider.isLoading ? null : _handleChangePassword,
                      isLoading: authProvider.isLoading,
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // ✅ Bouton annuler (seulement si ce n'est pas la première connexion)
                    if (!widget.isFirstLogin)
                      TextButton(
                        onPressed: authProvider.isLoading 
                            ? null 
                            : () => Navigator.of(context).pop(),
                        child: const Text('Annuler'),
                      ),
                    
                    const SizedBox(height: 24),
                    
                    // ✅ Affichage des erreurs
                    if (authProvider.error != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error, color: Colors.red, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                authProvider.error!,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () => authProvider.clearError(),
                              color: Colors.red,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
