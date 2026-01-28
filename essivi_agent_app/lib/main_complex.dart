import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/tour_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'utils/app_theme.dart';
import 'services/api_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialiser l'ApiClient (pas de méthode initialize nécessaire)
  ApiClient.instance;
  
  runApp(const EssiviAgentApp());
}

class EssiviAgentApp extends StatelessWidget {
  const EssiviAgentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => TourProvider()),
      ],
      child: MaterialApp(
        title: 'ESSIVI Agent',
        theme: AppTheme.lightTheme,
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // Initialiser l'authentification après le build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().initializeAuth();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Écran de chargement
        if (authProvider.isLoading) {
          return const SplashScreen();
        }
        
        // Utilisateur authentifié
        if (authProvider.isAuthenticated) {
          return const DashboardScreen();
        }
        
        // Utilisateur non authentifié
        return const LoginScreen();
      },
    );
  }
}
