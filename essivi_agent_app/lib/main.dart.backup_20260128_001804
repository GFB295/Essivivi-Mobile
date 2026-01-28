import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider_fixed.dart';
import 'providers/tour_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen_fixed.dart';
import 'screens/dashboard_screen.dart';
import 'screens/change_password_screen.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const EssiviAgentApp());
}

class EssiviAgentApp extends StatelessWidget {
  const EssiviAgentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ✅ Provider d'authentification moderne
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TourProvider()),
      ],
      child: MaterialApp(
        title: 'ESSIVI Agent',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        
        // ✅ Écran d'accueil avec initialisation moderne
        home: const AuthWrapper(),
        
        // ✅ Routes nommées pour la navigation
        routes: {
          '/login': (context) => const LoginScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/change-password': (context) => const ChangePasswordScreen(),
        },
        
        // ✅ Gestion des routes inconnues
        onUnknownRoute: (settings) {
          return MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          );
        },
      ),
    );
  }
}

// ✅ Wrapper d'authentification moderne
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // ✅ Initialiser l'authentification moderne
      final authProvider = context.read<AuthProvider>();
      await authProvider.initializeAuth();
    } catch (e) {
      // En cas d'erreur d'initialisation, continuer vers l'écran de connexion
      debugPrint('Erreur d\'initialisation: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      // ✅ Écran de chargement moderne pendant l'initialisation
      return const SplashScreen();
    }

    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // ✅ Gestion moderne des états d'authentification
        if (authProvider.isLoading) {
          return const SplashScreen();
        }

        if (authProvider.isAuthenticated && authProvider.currentAgent != null) {
          // ✅ Utilisateur connecté - vérifier si changement de mot de passe requis
          if (authProvider.mustChangePassword) {
            return const ChangePasswordScreen();
          } else {
            return const DashboardScreen();
          }
        } else {
          // ✅ Utilisateur non connecté - écran de connexion
          return const LoginScreen();
        }
      },
    );
  }
}