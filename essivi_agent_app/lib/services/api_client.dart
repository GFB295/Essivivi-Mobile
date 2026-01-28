import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../services/secure_storage_service.dart';
import '../utils/network_manager.dart';
import '../utils/error_handler.dart';

/// ✅ Client API robuste avec gestion automatique de l'authentification
class ApiClient {
  static const String baseUrl = 'http://localhost:5000/api';
  
  late Dio _dio;
  final SecureStorageService _storage = SecureStorageService.instance;
  final NetworkManager _network = NetworkManager.instance;
  final ErrorHandler _errorHandler = ErrorHandler.instance;
  
  // Singleton pattern
  static ApiClient? _instance;
  static ApiClient get instance => _instance ??= ApiClient._();
  
  ApiClient._() {
    _initializeDio();
  }

  /// ✅ Initialisation de Dio avec intercepteurs avancés
  void _initializeDio() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'User-Agent': 'ESSIVI-Mobile/1.0.0',
      },
      validateStatus: (status) => status != null && status < 500,
    ));

    // Intercepteur d'authentification
    _dio.interceptors.add(_createAuthInterceptor());
    
    // Intercepteur de gestion d'erreurs
    _dio.interceptors.add(_createErrorInterceptor());
    
    // Intercepteur de logging (debug uniquement)
    if (kDebugMode) {
      _dio.interceptors.add(_createLoggingInterceptor());
    }
  }

  /// ✅ Intercepteur d'authentification avec refresh automatique
  QueuedInterceptorsWrapper _createAuthInterceptor() {
    return QueuedInterceptorsWrapper(
      onRequest: (options, handler) async {
        try {
          // Ajouter le token d'authentification si disponible
          final token = await _storage.getAuthToken();
          if (token != null && token.isNotEmpty) {
            // Vérifier si le token n'est pas expiré
            if (!_isTokenExpired(token)) {
              options.headers['Authorization'] = 'Bearer $token';
            } else {
              // Tenter de rafraîchir le token
              final refreshed = await _refreshTokenSilently();
              if (refreshed) {
                final newToken = await _storage.getAuthToken();
                if (newToken != null) {
                  options.headers['Authorization'] = 'Bearer $newToken';
                }
              }
            }
          }
          handler.next(options);
        } catch (e) {
          if (kDebugMode) {
            print('🔐 Auth Interceptor Error: $e');
          }
          handler.next(options);
        }
      },
      onResponse: (response, handler) {
        // Traitement des réponses réussies
        if (kDebugMode && response.statusCode == 200) {
          print('✅ API Success: ${response.requestOptions.path}');
        }
        handler.next(response);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Token invalide ou expiré
          await _handleUnauthorized(error, handler);
        } else {
          handler.next(error);
        }
      },
    );
  }

  /// ✅ Intercepteur de gestion d'erreurs avancé
  QueuedInterceptorsWrapper _createErrorInterceptor() {
    return QueuedInterceptorsWrapper(
      onError: (error, handler) async {
        final processedError = await _errorHandler.handleError(error);
        
        // Créer une erreur personnalisée avec plus d'informations
        final customError = DioException(
          requestOptions: error.requestOptions,
          response: error.response,
          type: error.type,
          error: processedError,
        );
        
        handler.next(customError);
      },
    );
  }

  /// ✅ Intercepteur de logging pour le développement
  LogInterceptor _createLoggingInterceptor() {
    return LogInterceptor(
      requestBody: true,
      responseBody: true,
      requestHeader: false,
      responseHeader: false,
      error: true,
      logPrint: (obj) {
        if (kDebugMode) {
          print('🌐 API: $obj');
        }
      },
    );
  }

  /// ✅ Gestion des erreurs 401 avec retry automatique
  Future<void> _handleUnauthorized(DioException error, ErrorInterceptorHandler handler) async {
    try {
      // Tenter de rafraîchir le token
      final refreshed = await _refreshTokenSilently();
      
      if (refreshed) {
        // Retry la requête originale avec le nouveau token
        final newToken = await _storage.getAuthToken();
        if (newToken != null) {
          final options = error.requestOptions;
          options.headers['Authorization'] = 'Bearer $newToken';
          
          final retryResponse = await _dio.fetch(options);
          handler.resolve(retryResponse);
          return;
        }
      }
      
      // Si le refresh échoue, nettoyer les données d'auth
      await _clearAuthData();
      
      // Créer une erreur personnalisée
      final customError = DioException(
        requestOptions: error.requestOptions,
        response: error.response,
        type: DioExceptionType.badResponse,
        error: 'Session expirée. Veuillez vous reconnecter.',
      );
      
      handler.next(customError);
    } catch (e) {
      if (kDebugMode) {
        print('🔐 Unauthorized Handler Error: $e');
      }
      handler.next(error);
    }
  }

  /// ✅ Vérification de l'expiration du token JWT
  bool _isTokenExpired(String token) {
    try {
      return JwtDecoder.isExpired(token);
    } catch (e) {
      if (kDebugMode) {
        print('🔐 Token validation error: $e');
      }
      return true; // Considérer comme expiré en cas d'erreur
    }
  }

  /// ✅ Rafraîchissement silencieux du token
  Future<bool> _refreshTokenSilently() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        return false;
      }

      final response = await _dio.post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
        options: Options(
          headers: {'Authorization': null}, // Pas d'auth pour le refresh
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        if (data['access_token'] != null) {
          await _storage.setAuthToken(data['access_token']);
          return true;
        }
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('🔐 Silent refresh failed: $e');
      }
      return false;
    }
  }

  /// ✅ Nettoyage des données d'authentification
  Future<void> _clearAuthData() async {
    try {
      await _storage.clearAuthData();
    } catch (e) {
      if (kDebugMode) {
        print('🔐 Clear auth data error: $e');
      }
    }
  }

  // ==================== MÉTHODES D'AUTHENTIFICATION ====================

  /// ✅ Connexion directe pour mobile (sans OTP)
  Future<AuthResponse> loginDirect(String phone, String password) async {
    try {
      // Vérifier la connectivité
      if (!await _network.checkConnection()) {
        return AuthResponse.failure(
          message: 'Pas de connexion internet',
          code: 'NO_CONNECTION',
        );
      }

      final response = await _dio.post('/mobile/auth/login-direct', data: {
        'phone': phone,
        'password': password,
        'platform': 'mobile',
      });

      return _processAuthResponse(response);
    } catch (e) {
      return _handleAuthError(e);
    }
  }

  /// ✅ Connexion avec OTP (processus en 2 étapes)
  Future<AuthResponse> initiateLogin(String phone, String password) async {
    try {
      if (!await _network.checkConnection()) {
        return AuthResponse.failure(
          message: 'Pas de connexion internet',
          code: 'NO_CONNECTION',
        );
      }

      final response = await _dio.post('/auth/login', data: {
        'phone': phone,
        'password': password,
      });

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        
        if (data['success'] == true) {
          return AuthResponse.otpRequired(
            message: data['message'] ?? 'Code OTP envoyé',
            identifier: data['identifier'],
            expiresInMinutes: data['expires_in_minutes'] ?? 10,
            otp: kDebugMode ? data['otp'] : null, // OTP exposé en debug
          );
        }
      }

      return _processAuthResponse(response);
    } catch (e) {
      return _handleAuthError(e);
    }
  }

  /// ✅ Vérification OTP
  Future<AuthResponse> verifyOtp(String identifier, String otp) async {
    try {
      if (!await _network.checkConnection()) {
        return AuthResponse.failure(
          message: 'Pas de connexion internet',
          code: 'NO_CONNECTION',
        );
      }

      final response = await _dio.post('/auth/verify-otp', data: {
        'phone': identifier,
        'otp': otp,
      });

      return _processAuthResponse(response);
    } catch (e) {
      return _handleAuthError(e);
    }
  }

  /// ✅ Traitement des réponses d'authentification
  AuthResponse _processAuthResponse(Response response) {
    try {
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        
        if (data['success'] == true) {
          // Stocker les tokens
          if (data['access_token'] != null) {
            _storage.setAuthToken(data['access_token']);
          }
          if (data['refresh_token'] != null) {
            _storage.setRefreshToken(data['refresh_token']);
          }
          
          // Stocker les données utilisateur
          if (data['user'] != null) {
            _storage.setUserData(data['user']);
          }
          if (data['agent'] != null || data['livreur'] != null) {
            _storage.setAgentData(data['agent'] ?? data['livreur']);
          }
          
          return AuthResponse.success(
            message: data['message'] ?? 'Connexion réussie',
            user: data['user'],
            agent: data['agent'] ?? data['livreur'],
            mustChangePassword: data['must_change_password'] ?? false,
          );
        } else {
          return AuthResponse.failure(
            message: data['error'] ?? 'Erreur de connexion',
            code: data['code'] ?? 'AUTH_FAILED',
          );
        }
      }
      
      return AuthResponse.failure(
        message: 'Réponse serveur invalide',
        code: 'INVALID_RESPONSE',
      );
    } catch (e) {
      return AuthResponse.failure(
        message: 'Erreur de traitement de la réponse',
        code: 'PROCESSING_ERROR',
      );
    }
  }

  /// ✅ Gestion des erreurs d'authentification
  AuthResponse _handleAuthError(dynamic error) {
    if (error is DioException) {
      final response = error.response;
      
      if (response?.statusCode == 401) {
        final data = response?.data;
        if (data is Map<String, dynamic>) {
          return AuthResponse.failure(
            message: data['error'] ?? 'Identifiants invalides',
            code: data['code'] ?? 'INVALID_CREDENTIALS',
          );
        }
        return AuthResponse.failure(
          message: 'Identifiants invalides',
          code: 'INVALID_CREDENTIALS',
        );
      }
      
      if (response?.statusCode == 403) {
        final data = response?.data;
        if (data is Map<String, dynamic>) {
          return AuthResponse.failure(
            message: data['error'] ?? 'Compte verrouillé',
            code: data['code'] ?? 'ACCOUNT_LOCKED',
          );
        }
      }
      
      // Autres erreurs Dio
      return AuthResponse.failure(
        message: _errorHandler.handleError(error),
        code: 'CONNECTION_ERROR',
      );
    }
    
    return AuthResponse.failure(
      message: error.toString(),
      code: 'UNKNOWN_ERROR',
    );
  }

  // ==================== AUTRES MÉTHODES API ====================

  /// ✅ Changement de mot de passe
  Future<ApiResponse> changePassword(String currentPassword, String newPassword, String confirmPassword) async {
    try {
      final response = await _dio.post('/auth/change-password', data: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'confirm_password': confirmPassword,
      });

      if (response.statusCode == 200) {
        return ApiResponse.success(
          message: response.data['message'] ?? 'Mot de passe modifié avec succès',
          data: response.data,
        );
      }
      
      return ApiResponse.failure(
        message: response.data['error'] ?? 'Erreur lors du changement de mot de passe',
      );
    } catch (e) {
      return ApiResponse.failure(
        message: _errorHandler.getErrorMessage(e),
      );
    }
  }

  /// ✅ Récupération du profil
  Future<ApiResponse> getProfile() async {
    try {
      final response = await _dio.get('/mobile/auth/profile');
      
      if (response.statusCode == 200) {
        return ApiResponse.success(
          data: response.data,
        );
      }
      
      return ApiResponse.failure(
        message: 'Erreur lors du chargement du profil',
      );
    } catch (e) {
      return ApiResponse.failure(
        message: _errorHandler.getErrorMessage(e),
      );
    }
  }

  /// ✅ Mise à jour de la localisation
  Future<ApiResponse> updateLocation(double latitude, double longitude) async {
    try {
      final response = await _dio.post('/mobile/location/update', data: {
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': DateTime.now().toIso8601String(),
      });
      
      if (response.statusCode == 200) {
        return ApiResponse.success(
          message: 'Position mise à jour',
          data: response.data,
        );
      }
      
      return ApiResponse.failure(
        message: 'Erreur lors de la mise à jour de position',
      );
    } catch (e) {
      return ApiResponse.failure(
        message: _errorHandler.getErrorMessage(e),
      );
    }
  }

  /// ✅ Test de connectivité
  Future<bool> ping() async {
    try {
      final response = await _dio.get('/mobile/ping').timeout(
        const Duration(seconds: 5),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// ✅ Déconnexion
  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout').timeout(
        const Duration(seconds: 5),
      );
    } catch (e) {
      if (kDebugMode) {
        print('🔐 Logout error: $e');
      }
    } finally {
      await _clearAuthData();
    }
  }

  /// ✅ Vérification de l'authentification
  Future<bool> isAuthenticated() async {
    try {
      final token = await _storage.getAuthToken();
      if (token == null || token.isEmpty) {
        return false;
      }
      
      // Vérifier si le token n'est pas expiré
      if (_isTokenExpired(token)) {
        // Tenter de rafraîchir
        return await _refreshTokenSilently();
      }
      
      return true;
    } catch (e) {
      return false;
    }
  }
}

// ==================== CLASSES DE RÉPONSE ====================

/// ✅ Classe pour les réponses d'authentification
class AuthResponse {
  final bool success;
  final String message;
  final String? code;
  final Map<String, dynamic>? user;
  final Map<String, dynamic>? agent;
  final bool mustChangePassword;
  final bool requiresOtp;
  final String? otpIdentifier;
  final int? otpExpiresInMinutes;
  final String? debugOtp;

  AuthResponse._({
    required this.success,
    required this.message,
    this.code,
    this.user,
    this.agent,
    this.mustChangePassword = false,
    this.requiresOtp = false,
    this.otpIdentifier,
    this.otpExpiresInMinutes,
    this.debugOtp,
  });

  factory AuthResponse.success({
    required String message,
    Map<String, dynamic>? user,
    Map<String, dynamic>? agent,
    bool mustChangePassword = false,
  }) {
    return AuthResponse._(
      success: true,
      message: message,
      user: user,
      agent: agent,
      mustChangePassword: mustChangePassword,
    );
  }

  factory AuthResponse.failure({
    required String message,
    String? code,
  }) {
    return AuthResponse._(
      success: false,
      message: message,
      code: code,
    );
  }

  factory AuthResponse.otpRequired({
    required String message,
    required String identifier,
    required int expiresInMinutes,
    String? otp,
  }) {
    return AuthResponse._(
      success: false,
      message: message,
      requiresOtp: true,
      otpIdentifier: identifier,
      otpExpiresInMinutes: expiresInMinutes,
      debugOtp: otp,
    );
  }

  @override
  String toString() {
    return 'AuthResponse(success: $success, message: $message, code: $code, requiresOtp: $requiresOtp)';
  }
}

/// ✅ Classe pour les réponses API génériques
class ApiResponse {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;
  final String? code;

  ApiResponse._({
    required this.success,
    required this.message,
    this.data,
    this.code,
  });

  factory ApiResponse.success({
    String message = 'Succès',
    Map<String, dynamic>? data,
  }) {
    return ApiResponse._(
      success: true,
      message: message,
      data: data,
    );
  }

  factory ApiResponse.failure({
    required String message,
    String? code,
  }) {
    return ApiResponse._(
      success: false,
      message: message,
      code: code,
    );
  }

  @override
  String toString() {
    return 'ApiResponse(success: $success, message: $message, code: $code)';
  }
}