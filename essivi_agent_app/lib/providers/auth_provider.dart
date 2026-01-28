import 'package:flutter/foundation.dart';
import '../models/agent.dart';

/// ✅ Provider d'authentification simplifié pour les tests
class AuthProvider with ChangeNotifier {
  Agent? _currentAgent;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;
  bool _mustChangePassword = false;

  // Getters
  Agent? get currentAgent => _currentAgent;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get mustChangePassword => _mustChangePassword;

  /// ✅ Initialisation simple
  Future<void> initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulation d'une vérification d'authentification
      await Future.delayed(const Duration(seconds: 1));
      
      // Pour les tests, on commence toujours non authentifié
      _isAuthenticated = false;
      _currentAgent = null;
    } catch (e) {
      _error = 'Erreur lors de l\'initialisation: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ✅ Connexion directe simplifiée
  Future<AuthResult> loginDirect(String phone, String password) async {
    _setLoading(true);
    _clearError();

    try {
      // Simulation d'une requête API
      await Future.delayed(const Duration(seconds: 2));

      // Vérifier les identifiants de test
      if (phone == '+22891234567' && password == 'agent123') {
        // Créer un agent de test
        _currentAgent = Agent(
          id: '8',
          agentCode: 'AGT-001',
          firstName: 'Marco',
          lastName: 'Labour',
          phone: phone,
          email: 'marco.labour@essivi.com',
          isActive: true,
          createdAt: DateTime.now(),
        );
        
        _isAuthenticated = true;
        _mustChangePassword = false;
        
        _setLoading(false);
        notifyListeners();
        
        return AuthResult.success(
          message: 'Connexion réussie',
          mustChangePassword: false,
        );
      } else {
        return _handleAuthFailure('Identifiants invalides', 'INVALID_CREDENTIALS');
      }
    } catch (e) {
      return _handleAuthFailure(e.toString(), 'CONNECTION_ERROR');
    }
  }

  /// ✅ Déconnexion
  Future<void> logout() async {
    _setLoading(true);

    try {
      await Future.delayed(const Duration(milliseconds: 500));
    } finally {
      await _clearAuthState();
      _setLoading(false);
      notifyListeners();
    }
  }

  /// ✅ Changement de mot de passe
  Future<AuthResult> changePassword(String currentPassword, String newPassword, String confirmPassword) async {
    _setLoading(true);
    _clearError();

    try {
      // Validation côté client
      if (newPassword != confirmPassword) {
        return _handleAuthFailure('Les mots de passe ne correspondent pas', 'PASSWORD_MISMATCH');
      }

      if (newPassword.length < 6) {
        return _handleAuthFailure('Le mot de passe doit contenir au moins 6 caractères', 'PASSWORD_TOO_SHORT');
      }

      // Simulation d'une requête API
      await Future.delayed(const Duration(seconds: 1));
      
      _mustChangePassword = false;
      _setLoading(false);
      notifyListeners();
      
      return AuthResult.success(
        message: 'Mot de passe changé avec succès',
      );
    } catch (e) {
      return _handleAuthFailure(e.toString(), 'CONNECTION_ERROR');
    }
  }

  // ==================== MÉTHODES PRIVÉES ====================

  void _setLoading(bool loading) {
    _isLoading = loading;
  }

  void _setError(String? error) {
    _error = error;
  }

  void _clearError() {
    _error = null;
  }

  Future<void> _clearAuthState() async {
    _currentAgent = null;
    _isAuthenticated = false;
    _mustChangePassword = false;
    _error = null;
  }

  /// ✅ Gestion des échecs d'authentification
  AuthResult _handleAuthFailure(String message, String code) {
    _setError(message);
    _setLoading(false);
    notifyListeners();
    
    return AuthResult.failure(
      message: message,
      code: code,
    );
  }

  // ==================== MÉTHODES PUBLIQUES UTILITAIRES ====================

  void clearError() {
    _clearError();
    notifyListeners();
  }

  /// ✅ Obtenir les informations de débogage
  Map<String, dynamic> getDebugInfo() {
    return {
      'is_authenticated': _isAuthenticated,
      'is_loading': _isLoading,
      'has_error': _error != null,
      'error': _error,
      'must_change_password': _mustChangePassword,
      'current_agent_id': _currentAgent?.id,
    };
  }
}

/// ✅ Classe pour les résultats d'authentification
class AuthResult {
  final bool success;
  final String message;
  final String? code;
  final bool mustChangePassword;

  AuthResult._({
    required this.success,
    required this.message,
    this.code,
    this.mustChangePassword = false,
  });

  factory AuthResult.success({
    required String message,
    bool mustChangePassword = false,
  }) {
    return AuthResult._(
      success: true,
      message: message,
      mustChangePassword: mustChangePassword,
    );
  }

  factory AuthResult.failure({
    required String message,
    String? code,
  }) {
    return AuthResult._(
      success: false,
      message: message,
      code: code,
    );
  }

  @override
  String toString() {
    return 'AuthResult(success: $success, message: $message, code: $code)';
  }
}