import 'package:flutter/foundation.dart';
import '../models/agent.dart';
import '../services/api_client.dart';
import '../services/secure_storage_service.dart';
import '../utils/network_manager.dart';

/// ✅ Provider d'authentification moderne avec gestion avancée des erreurs
class AuthProviderEnhanced with ChangeNotifier {
  final ApiClient _apiClient = ApiClient.instance;
  final SecureStorageService _storage = SecureStorageService.instance;
  final NetworkManager _network = NetworkManager.instance;

  Agent? _currentAgent;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;
  bool _mustChangePassword = false;
  bool _requiresOtp = false;
  String? _otpIdentifier;
  int? _otpExpiresInMinutes;
  String? _debugOtp;

  // Getters
  Agent? get currentAgent => _currentAgent;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get mustChangePassword => _mustChangePassword;
  bool get requiresOtp => _requiresOtp;
  String? get otpIdentifier => _otpIdentifier;
  int? get otpExpiresInMinutes => _otpExpiresInMinutes;
  String? get debugOtp => _debugOtp;

  /// ✅ Initialisation moderne de l'authentification
  Future<void> initializeAuth() async {
    _isLoading = true;

    try {
      // Vérifier si l'utilisateur est déjà authentifié
      final isAuth = await _apiClient.isAuthenticated();
      
      if (isAuth) {
        // Récupérer les données stockées
        final userData = await _storage.getUserData();
        final agentData = await _storage.getAgentData();
        
        if (userData != null) {
          // Créer l'agent à partir des données stockées
          _currentAgent = _createAgentFromData(userData, agentData);
          _isAuthenticated = true;
          
          // Vérifier la validité du profil en arrière-plan
          _validateProfileInBackground();
        }
      }
    } catch (e) {
      _error = 'Erreur lors de l\'initialisation: ${e.toString()}';
      await _clearAuthState();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ✅ Validation du profil en arrière-plan
  Future<void> _validateProfileInBackground() async {
    try {
      final response = await _apiClient.getProfile();
      if (!response.success) {
        // Profil invalide, déconnecter silencieusement
        await _clearAuthState();
      }
    } catch (e) {
      if (kDebugMode) {
        print('🔐 Background profile validation failed: $e');
      }
      // En cas d'erreur critique, déconnecter
      if (e.toString().contains('401') || e.toString().contains('INVALID_CREDENTIALS')) {
        await _clearAuthState();
      }
    }
  }

  /// ✅ Connexion directe (sans OTP) - Recommandée pour mobile
  Future<AuthResult> loginDirect(String phone, String password) async {
    _setLoading(true);
    _clearError();
    _clearOtpState();

    try {
      // Vérifier la connectivité
      if (!await _network.checkConnection()) {
        return _handleAuthFailure('Pas de connexion internet', 'NO_CONNECTION');
      }

      final response = await _apiClient.loginDirect(phone, password);
      
      if (response.success) {
        // Connexion réussie
        _mustChangePassword = response.mustChangePassword;
        
        if (response.user != null) {
          _currentAgent = _createAgentFromData(response.user!, response.agent);
          _isAuthenticated = true;
          
          _setLoading(false);
          notifyListeners();
          
          return AuthResult.success(
            message: response.message,
            mustChangePassword: _mustChangePassword,
          );
        }
      }
      
      // Échec de connexion
      return _handleAuthFailure(response.message, response.code ?? 'AUTH_FAILED');
      
    } catch (e) {
      return _handleAuthFailure(e.toString(), 'CONNECTION_ERROR');
    }
  }

  /// ✅ Connexion avec OTP (processus en 2 étapes)
  Future<AuthResult> initiateLogin(String phone, String password) async {
    _setLoading(true);
    _clearError();
    _clearOtpState();

    try {
      // Vérifier la connectivité
      if (!await _network.checkConnection()) {
        return _handleAuthFailure('Pas de connexion internet', 'NO_CONNECTION');
      }

      final response = await _apiClient.initiateLogin(phone, password);
      
      if (response.requiresOtp) {
        // OTP requis
        _requiresOtp = true;
        _otpIdentifier = response.otpIdentifier;
        _otpExpiresInMinutes = response.otpExpiresInMinutes;
        _debugOtp = response.debugOtp;
        
        _setLoading(false);
        notifyListeners();
        
        return AuthResult.otpRequired(
          message: response.message,
          identifier: response.otpIdentifier!,
          expiresInMinutes: response.otpExpiresInMinutes!,
          debugOtp: response.debugOtp,
        );
      } else if (response.success) {
        // Connexion directe réussie
        return _handleAuthSuccess(response);
      }
      
      // Échec de connexion
      return _handleAuthFailure(response.message, response.code ?? 'AUTH_FAILED');
      
    } catch (e) {
      return _handleAuthFailure(e.toString(), 'CONNECTION_ERROR');
    }
  }

  /// ✅ Vérification OTP
  Future<AuthResult> verifyOtp(String otp) async {
    if (!_requiresOtp || _otpIdentifier == null) {
      return AuthResult.failure(
        message: 'Aucune session OTP en cours',
        code: 'NO_OTP_SESSION',
      );
    }

    _setLoading(true);
    _clearError();

    try {
      final response = await _apiClient.verifyOtp(_otpIdentifier!, otp);
      
      if (response.success) {
        return _handleAuthSuccess(response);
      }
      
      return _handleAuthFailure(response.message, response.code ?? 'OTP_VERIFICATION_FAILED');
      
    } catch (e) {
      return _handleAuthFailure(e.toString(), 'CONNECTION_ERROR');
    }
  }

  /// ✅ Gestion du succès d'authentification
  AuthResult _handleAuthSuccess(AuthResponse response) {
    _mustChangePassword = response.mustChangePassword;
    _clearOtpState();
    
    if (response.user != null) {
      _currentAgent = _createAgentFromData(response.user!, response.agent);
      _isAuthenticated = true;
      
      _setLoading(false);
      notifyListeners();
      
      return AuthResult.success(
        message: response.message,
        mustChangePassword: _mustChangePassword,
      );
    }
    
    return _handleAuthFailure('Données utilisateur manquantes', 'INVALID_USER_DATA');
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

  /// ✅ Changement de mot de passe moderne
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

      final response = await _apiClient.changePassword(currentPassword, newPassword, confirmPassword);
      
      if (response.success) {
        _mustChangePassword = false;
        _setLoading(false);
        notifyListeners();
        
        return AuthResult.success(
          message: response.message,
        );
      } else {
        return _handleAuthFailure(response.message, 'CHANGE_PASSWORD_FAILED');
      }
    } catch (e) {
      return _handleAuthFailure(e.toString(), 'CONNECTION_ERROR');
    }
  }

  /// ✅ Déconnexion moderne
  Future<void> logout() async {
    _setLoading(true);

    try {
      await _apiClient.logout();
    } catch (e) {
      if (kDebugMode) {
        print('🔐 Logout error: $e');
      }
    } finally {
      await _clearAuthState();
      _setLoading(false);
      notifyListeners();
    }
  }

  /// ✅ Rafraîchissement du profil
  Future<void> refreshProfile() async {
    if (!_isAuthenticated) return;

    try {
      final response = await _apiClient.getProfile();
      
      if (response.success && response.data != null) {
        final userData = response.data!['user'];
        final agentData = response.data!['livreur'] ?? response.data!['agent'];
        
        if (userData != null) {
          _currentAgent = _createAgentFromData(userData, agentData);
          notifyListeners();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('🔐 Profile refresh error: $e');
      }
      // En cas d'erreur 401, déconnecter
      if (e.toString().contains('401') || e.toString().contains('Session expirée')) {
        await _clearAuthState();
      }
    }
  }

  /// ✅ Mise à jour de la localisation
  Future<bool> updateLocation(double latitude, double longitude) async {
    try {
      final response = await _apiClient.updateLocation(latitude, longitude);
      return response.success;
    } catch (e) {
      if (kDebugMode) {
        print('🔐 Location update error: $e');
      }
      return false;
    }
  }

  /// ✅ Test de connectivité
  Future<bool> testConnection() async {
    try {
      return await _apiClient.ping();
    } catch (e) {
      return false;
    }
  }

  // ==================== MÉTHODES PRIVÉES ====================

  /// ✅ Créer un agent à partir des données
  Agent _createAgentFromData(Map<String, dynamic> userData, Map<String, dynamic>? agentData) {
    return Agent(
      id: userData['id']?.toString() ?? '0',
      agentCode: agentData?['employee_code'] ?? 'AGT-${userData['id'] ?? '000'}',
      firstName: userData['first_name'] ?? 'Agent',
      lastName: userData['last_name'] ?? 'Test',
      phone: userData['phone'] ?? '',
      email: userData['email'],
      isActive: userData['is_active'] ?? true,
      createdAt: userData['created_at'] != null 
          ? DateTime.tryParse(userData['created_at']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
  }

  void _setError(String? error) {
    _error = error;
  }

  void _clearError() {
    _error = null;
  }

  void _clearOtpState() {
    _requiresOtp = false;
    _otpIdentifier = null;
    _otpExpiresInMinutes = null;
    _debugOtp = null;
  }

  Future<void> _clearAuthState() async {
    _currentAgent = null;
    _isAuthenticated = false;
    _mustChangePassword = false;
    _error = null;
    _clearOtpState();
    notifyListeners();
  }

  // ==================== MÉTHODES PUBLIQUES UTILITAIRES ====================

  void clearError() {
    _clearError();
    notifyListeners();
  }

  Future<bool> hasValidToken() async {
    try {
      return await _apiClient.isAuthenticated();
    } catch (e) {
      return false;
    }
  }

  /// ✅ Obtenir les informations de débogage
  Map<String, dynamic> getDebugInfo() {
    return {
      'is_authenticated': _isAuthenticated,
      'is_loading': _isLoading,
      'has_error': _error != null,
      'error': _error,
      'must_change_password': _mustChangePassword,
      'requires_otp': _requiresOtp,
      'otp_identifier': _otpIdentifier,
      'otp_expires_in_minutes': _otpExpiresInMinutes,
      'debug_otp': _debugOtp,
      'current_agent_id': _currentAgent?.id,
      'network_connected': _network.isConnected,
    };
  }
}

/// ✅ Classe pour les résultats d'authentification
class AuthResult {
  final bool success;
  final String message;
  final String? code;
  final bool mustChangePassword;
  final bool requiresOtp;
  final String? otpIdentifier;
  final int? otpExpiresInMinutes;
  final String? debugOtp;

  AuthResult._({
    required this.success,
    required this.message,
    this.code,
    this.mustChangePassword = false,
    this.requiresOtp = false,
    this.otpIdentifier,
    this.otpExpiresInMinutes,
    this.debugOtp,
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

  factory AuthResult.otpRequired({
    required String message,
    required String identifier,
    required int expiresInMinutes,
    String? debugOtp,
  }) {
    return AuthResult._(
      success: false,
      message: message,
      requiresOtp: true,
      otpIdentifier: identifier,
      otpExpiresInMinutes: expiresInMinutes,
      debugOtp: debugOtp,
    );
  }

  @override
  String toString() {
    return 'AuthResult(success: $success, message: $message, code: $code, requiresOtp: $requiresOtp)';
  }
}