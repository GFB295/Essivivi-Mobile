import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider_fixed.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import 'change_password_screen.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProviderEnhanced>();
    
    // ✅ Utilisation de la nouvelle méthode de connexion moderne
    final result = await authProvider.login(
      _phoneController.text.trim(),
      _passwordController.text,
    );

    if (mounted) {
      if (result.success) {
        // ✅ Connexion réussie - vérifier si changement de mot de passe requis
        if (result.mustChangePassword) {
          // Rediriger vers l'écran de changement de mot de passe
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const ChangePasswordScreen(),
            ),
          );
        } else {
          // Rediriger vers le dashboard
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const DashboardScreen(),
            ),
          );
        }
        
        // Afficher un message de succès
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        // ✅ Gestion moderne des erreurs avec codes spécifiques
        String errorMessage = result.message;
        Color errorColor = Colors.red;
        
        // Personnaliser le message selon le code d'erreur
        switch (result.code) {
          case 'INVALID_CREDENTIALS':
            errorMessage = 'Numéro de téléphone ou mot de passe incorrect';
            break;
          case 'ACCOUNT_LOCKED':
            errorMessage = 'Compte temporairement verrouillé. Réessayez plus tard.';
            errorColor = Colors.orange;
            break;
          case 'ACCOUNT_DISABLED':
            errorMessage = 'Compte désactivé. Contactez l\'administrateur.';
            break;
          case 'CONNECTION_ERROR':
            errorMessage = 'Problème de connexion. Vérifiez votre internet.';
            errorColor = Colors.blue;
            break;
          default:
            // Utiliser le message par défaut
            break;
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: errorColor,
            duration: const Duration(seconds: 4),
            action: result.code == 'CONNECTION_ERROR' 
              ? SnackBarAction(
                  label: 'Réessayer',
                  textColor: Colors.white,
                  onPressed: _handleLogin,
                )
              : null,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 60),
                
                // ✅ Logo et titre modernisés
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).primaryColor,
                              Theme.of(context).primaryColor.withValues(alpha: 0.8),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.water_drop,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      Text(
                        'ESSIVI Agent',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                      
                      Text(
                        'Connectez-vous à votre compte',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 50),
                
                // ✅ Champ téléphone avec validation améliorée
                CustomTextField(
                  controller: _phoneController,
                  label: 'Numéro de téléphone',
                  hint: '+228XXXXXXXX',
                  prefixIcon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez saisir votre numéro de téléphone';
                    }
                    
                    // Normaliser le numéro (ajouter +228 si manquant)
                    String normalizedPhone = value.trim();
                    if (normalizedPhone.startsWith('0')) {
                      normalizedPhone = '+228${normalizedPhone.substring(1)}';
                      _phoneController.text = normalizedPhone;
                    } else if (!normalizedPhone.startsWith('+228')) {
                      if (normalizedPhone.length == 8) {
                        normalizedPhone = '+228$normalizedPhone';
                        _phoneController.text = normalizedPhone;
                      }
                    }
                    
                    if (!RegExp(r'^\+228\d{8}$').hasMatch(normalizedPhone)) {
                      return 'Format: +228XXXXXXXX (8 chiffres après +228)';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 20),
                
                // ✅ Champ mot de passe avec validation améliorée
                CustomTextField(
                  controller: _passwordController,
                  label: 'Mot de passe',
                  hint: 'Saisissez votre mot de passe',
                  prefixIcon: Icons.lock,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez saisir votre mot de passe';
                    }
                    if (value.length < 3) {
                      return 'Le mot de passe doit contenir au moins 3 caractères';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 16),
                
                // ✅ Options de connexion
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (value) {
                        setState(() {
                          _rememberMe = value ?? false;
                        });
                      },
                    ),
                    const Text('Se souvenir de moi'),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        // ✅ Information sur la récupération de mot de passe
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Mot de passe oublié'),
                            content: const Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Pour récupérer votre mot de passe, contactez votre administrateur:'),
                                SizedBox(height: 12),
                                Text('📞 Téléphone: +228 XX XX XX XX'),
                                SizedBox(height: 8),
                                Text('📧 Email: admin@essivi.tg'),
                                SizedBox(height: 8),
                                Text('🕒 Horaires: 8h - 18h (Lun-Ven)'),
                              ],
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Fermer'),
                              ),
                            ],
                          ),
                        );
                      },
                      child: const Text('Mot de passe oublié ?'),
                    ),
                  ],
                ),
                
                const SizedBox(height: 30),
                
                // ✅ Bouton de connexion moderne avec gestion d'état
                Consumer<AuthProviderEnhanced>(
                  builder: (context, authProvider, child) {
                    return CustomButton(
                      text: authProvider.isLoading ? 'Connexion...' : 'Se connecter',
                      onPressed: authProvider.isLoading ? null : _handleLogin,
                      isLoading: authProvider.isLoading,
                    );
                  },
                ),
                
                const SizedBox(height: 20),
                
                // ✅ Indicateur d'erreur moderne
                Consumer<AuthProviderEnhanced>(
                  builder: (context, authProvider, child) {
                    if (authProvider.error != null) {
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: Colors.red[700], size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                authProvider.error!,
                                style: TextStyle(
                                  color: Colors.red[700],
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: authProvider.clearError,
                              color: Colors.red[700],
                            ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                
                const SizedBox(height: 30),
                
                // ✅ Informations de contact modernisées
                Center(
                  child: Column(
                    children: [
                      Text(
                        'Besoin d\'aide ?',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Row(
                                children: [
                                  Icon(Icons.support_agent, color: Theme.of(context).primaryColor),
                                  const SizedBox(width: 8),
                                  const Text('Support Technique'),
                                ],
                              ),
                              content: const Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ListTile(
                                    leading: Icon(Icons.phone, color: Colors.green),
                                    title: Text('+228 XX XX XX XX'),
                                    subtitle: Text('Appel direct'),
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  ListTile(
                                    leading: Icon(Icons.email, color: Colors.blue),
                                    title: Text('support@essivi.tg'),
                                    subtitle: Text('Email support'),
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  ListTile(
                                    leading: Icon(Icons.schedule, color: Colors.orange),
                                    title: Text('8h - 18h (Lun-Ven)'),
                                    subtitle: Text('Horaires d\'ouverture'),
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Fermer'),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(Icons.help_outline),
                        label: const Text('Contacter le support'),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // ✅ Version de l'application
                Center(
                  child: Text(
                    'Version 1.0.0 - ESSIVI Agent',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}