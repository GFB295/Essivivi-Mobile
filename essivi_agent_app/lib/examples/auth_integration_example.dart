// Exemple d'intégration de la nouvelle solution d'authentification
// Remplacez votre AuthProvider existant par cette implémentation

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider_enhanced.dart';
import '../services/api_client.dart';
import 'package:flutter/foundation.dart';

class AuthIntegrationExample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProviderEnhanced(),
      child: MaterialApp(
        title: 'ESSIVI Mobile',
        home: AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProviderEnhanced>(
      builder: (context, auth, child) {
        if (auth.isLoading) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (auth.isAuthenticated) {
          if (auth.mustChangePassword) {
            return ChangePasswordScreen();
          }
          return DashboardScreen();
        }
        
        return LoginScreen();
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Connexion Agent')),
      body: Consumer<AuthProviderEnhanced>(
        builder: (context, auth, child) {
          return Padding(
            padding: EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Affichage des erreurs
                  if (auth.error != null)
                    Container(
                      padding: EdgeInsets.all(12),
                      margin: EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error, color: Colors.red),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              auth.error!,
                              style: TextStyle(color: Colors.red.shade700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  // Champ téléphone
                  TextFormField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: 'Numéro de téléphone',
                      prefixText: '+228',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Numéro de téléphone requis';
                      }
                      return null;
                    },
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Champ mot de passe
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Mot de passe requis';
                      }
                      return null;
                    },
                  ),
                  
                  SizedBox(height: 24),
                  
                  // Bouton de connexion
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: auth.isLoading ? null : _handleLogin,
                      child: auth.isLoading
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text('Connexion en cours...'),
                              ],
                            )
                          : Text('Se connecter'),
                    ),
                  ),
                  
                  // Informations de débogage (mode développement uniquement)
                  if (kDebugMode) ...[
                    SizedBox(height: 24),
                    ExpansionTile(
                      title: Text('Informations de débogage'),
                      children: [
                        Text('Debug Info: ${auth.getDebugInfo()}'),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    
    final auth = Provider.of<AuthProviderEnhanced>(context, listen: false);
    
    // Construire le numéro complet
    final fullPhone = '+228${_phoneController.text}';
    
    final result = await auth.loginDirect(fullPhone, _passwordController.text);
    
    if (!result.success) {
      // L'erreur est déjà gérée par le provider
      // L'interface se met à jour automatiquement
    }
  }
}

// Écrans supplémentaires (à implémenter selon vos besoins)
class ChangePasswordScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Changer le mot de passe')),
      body: Center(
        child: Text('Écran de changement de mot de passe'),
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tableau de bord'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              Provider.of<AuthProviderEnhanced>(context, listen: false).logout();
            },
          ),
        ],
      ),
      body: Center(
        child: Text('Bienvenue dans l\'application ESSIVI Mobile!'),
      ),
    );
  }
}