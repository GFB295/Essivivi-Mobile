import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/tour_provider.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/splash_screen.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ✅ AuthProvider en premier (dépendances)
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // ✅ TourProvider peut dépendre d'AuthProvider
        ChangeNotifierProvider(create: (_) => TourProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'ESSIVI Agent',
        theme: AppTheme.lightTheme,
        // ✅ Maintenant tous les écrans ont accès aux Providers
        home: const AuthWrapper(),
      ),
    );
  }
}

/// ✅ Wrapper qui gère la navigation selon l'état d'authentification
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // ✅ Initialiser l'authentification au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().initializeAuth();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // ✅ Écran de chargement pendant l'initialisation
        if (authProvider.isLoading) {
          return const SplashScreen();
        }

        // ✅ Navigation selon l'état d'authentification
        if (authProvider.isAuthenticated) {
          return const DashboardScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}