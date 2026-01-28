import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/agent.dart';
import '../services/api_service_fixed.dart';

class AuthProvider with ChangeNotifier {
  // ✅ Configuration moderne de flutter_secure_storage
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
    wOptions: WindowsOptions(),
    lOptions: LinuxOptions(),
    webOptions: WebOptions(
      dbName: 'essivi_auth_storage',
      publicKey: 'essivi_auth_key',
    ),
  );

  final ApiService _apiService = ApiService();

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

  // ✅ Initialisation moderne de l'authentification
  Future<void> initializeAuth() async {
    _setLoading(true);

    try {
      // Vérifier si l'utilisateur est déjà authentifié
      final isAuth = await _apiService.isAuthenticated();
      
      if (isAuth) {
        // Récupérer les données stockées
        final userData = await _apiService.getStoredUserData();
        final agentData = await _apiService.getStoredAgentData();
        
        if (userData != null) {
          // Créer l'agent à partir des données stockées
          _currentAgent = _createAgentFromData(userData, agentData);
          _isAuthenticated = true;
          
          // Vérifier la validité du token en arrière-plan
          _validateTokenInBackground();
        }
      }
    } catch (e) {
      _setError('Erreur lors de l\'initialisation: ${e.toString()}');
      await _clearAuthState();
    } finally {
      _setLoading(false);
    }
  }

  // ✅ Validation du token en arrière-plan
  Future<void> _validateTokenInBackground() async {
    try {
      await _apiService.getAgentProfile();
      // Si aucune erreur, le token est valide
    } catch (e) {
      // Token invalide, déconnecter silencieusement
      await _clearAuthState();
    }
  }

  // ✅ Connexion moderne avec gestion des erreurs améliorée
  Future<AuthResult> login(String phone, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _apiService.login(phone, password);
      
      if (response['success'] == true) {
        // Connexion réussie
        _mustChangePassword = response['must_change_password'] ?? false;
        
        if (response['user'] != null) {
          _currentAgent = _createAgentFromData(
            response['user'], 
            response['agent'] ?? response['livreur']
          );
          _isAuthenticated = true;
          
          _setLoading(false);
          return AuthResult.success(
            message: response['message'] ?? 'Connexion réussie',
            mustChangePassword: _mustChangePassword,
          );
        }
      }
      
      // Échec de connexion
      final errorMessage = response['error'] ?? 'Erreur de connexion inconnue';
      final errorCode = response['code'] ?? 'UNKNOWN_ERROR';
      
      _setError(errorMessage);
      _setLoading(false);
      
      return AuthResult.failure(
        message: errorMessage,
        code: errorCode,
      );
      
    } catch (e) {
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setError(errorMessage);
      _setLoading(false);
      
      return AuthResult.failure(
        message: errorMessage,
        code: 'CONNECTION_ERROR',
      );
    }
  }

  // ✅ Changement de mot de passe moderne
  Future<AuthResult> changePassword(String currentPassword, String newPassword, String confirmPassword) async {
    _setLoading(true);
    _clearError();

    try {
      // Validation côté client
      if (newPassword != confirmPassword) {
        _setError('Les mots de passe ne correspondent pas');
        _setLoading(false);
        return AuthResult.failure(
          message: 'Les mots de passe ne correspondent pas',
          code: 'PASSWORD_MISMATCH',
        );
      }

      if (newPassword.length < 6) {
        _setError('Le mot de passe doit contenir au moins 6 caractères');
        _setLoading(false);
        return AuthResult.failure(
          message: 'Le mot de passe doit contenir au moins 6 caractères',
          code: 'PASSWORD_TOO_SHORT',
        );
      }

      final result = await _apiService.changePassword(currentPassword, newPassword, confirmPassword);
      
      if (result['success'] == true) {
        _mustChangePassword = false;
        _setLoading(false);
        
        return AuthResult.success(
          message: result['message'] ?? 'Mot de passe modifié avec succès',
        );
      } else {
        _setError(result['message'] ?? 'Erreur lors du changement de mot de passe');
        _setLoading(false);
        
        return AuthResult.failure(
          message: result['message'] ?? 'Erreur lors du changement de mot de passe',
          code: 'CHANGE_PASSWORD_FAILED',
        );
      }
    } catch (e) {
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setError(errorMessage);
      _setLoading(false);
      
      return AuthResult.failure(
        message: errorMessage,
        code: 'CONNECTION_ERROR',
      );
    }
  }

  // ✅ Déconnexion moderne
  Future<void> logout() async {
    _setLoading(true);

    try {
      await _apiService.logout();
    } catch (e) {
      // Ignorer les erreurs de déconnexion serveur
      if (kDebugMode) {
        print('Erreur lors de la déconnexion serveur: $e');
      }
    } finally {
      await _clearAuthState();
      _setLoading(false);
    }
  }

  // ✅ Mise à jour du profil
  Future<AuthResult> updateProfile(Agent updatedAgent) async {
    _setLoading(true);
    _clearError();

    try {
      final profileData = await _apiService.updateAgentProfile(updatedAgent.toJson());
      
      if (profileData['user'] != null) {
        _currentAgent = _createAgentFromData(
          profileData['user'],
          profileData['agent'] ?? profileData['livreur']
        );
        
        _setLoading(false);
        return AuthResult.success(
          message: 'Profil mis à jour avec succès',
        );
      }
      
      throw Exception('Données de profil invalides');
    } catch (e) {
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setError(errorMessage);
      _setLoading(false);
      
      return AuthResult.failure(
        message: errorMessage,
        code: 'UPDATE_PROFILE_FAILED',
      );
    }
  }

  // ✅ Rafraîchissement du profil
  Future<void> refreshProfile() async {
    if (!_isAuthenticated) return;

    try {
      final profileData = await _apiService.getAgentProfile();
      
      if (profileData['data'] != null) {
        final userData = profileData['data'];
        final agentData = userData['agent'] ?? userData['livreur'];
        
        _currentAgent = _createAgentFromData(userData, agentData);
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors du rafraîchissement du profil: $e');
      }
      // En cas d'erreur 401, déconnecter
      if (e.toString().contains('401') || e.toString().contains('Session expirée')) {
        await _clearAuthState();
      }
    }
  }

  // ✅ Méthodes privées utilitaires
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
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> _clearAuthState() async {
    _currentAgent = null;
    _isAuthenticated = false;
    _mustChangePassword = false;
    _error = null;
    notifyListeners();
  }

  // ✅ Méthodes publiques utilitaires
  void clearError() {
    _clearError();
  }

  Future<bool> hasValidToken() async {
    try {
      return await _apiService.isAuthenticated();
    } catch (e) {
      return false;
    }
  }

  // ✅ Mise à jour du statut de l'agent
  Future<bool> updateAgentStatus({bool? isAvailable, bool? isOnDuty}) async {
    try {
      final success = await _apiService.updateStatus(
        isAvailable: isAvailable,
        isOnDuty: isOnDuty,
      );
      
      if (success && _currentAgent != null) {
        // Mettre à jour localement (optionnel, selon votre modèle Agent)
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur mise à jour statut agent: $e');
      }
      return false;
    }
  }

  // ✅ Mise à jour de la localisation
  Future<bool> updateLocation(double latitude, double longitude) async {
    try {
      return await _apiService.updateLocation(latitude, longitude);
    } catch (e) {
      if (kDebugMode) {
        print('Erreur mise à jour localisation: $e');
      }
      return false;
    }
  }
}

// ✅ Classe pour les résultats d'authentification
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
    return 'AuthResult(success: $success, message: $message, code: $code, mustChangePassword: $mustChangePassword)';
  }
}