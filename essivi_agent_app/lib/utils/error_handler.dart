import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// ✅ Gestionnaire d'erreurs centralisé pour l'application ESSIVI
class ErrorHandler {
  // Singleton pattern
  static ErrorHandler? _instance;
  static ErrorHandler get instance => _instance ??= ErrorHandler._();
  
  ErrorHandler._();

  /// ✅ Traitement principal des erreurs
  String handleError(dynamic error) {
    if (error is DioException) {
      return _handleDioError(error);
    } else if (error is String) {
      return error;
    } else {
      return 'Une erreur inattendue s\'est produite';
    }
  }

  /// ✅ Méthode pour compatibilité avec l'ancien code
  String processApiError(dynamic error) {
    return handleError(error);
  }

  /// ✅ Méthode pour compatibilité avec l'ancien code
  String getDioErrorMessage(DioException error) {
    return _handleDioError(error);
  }

  /// ✅ Méthode pour compatibilité avec l'ancien code
  String getErrorMessage(dynamic error) {
    return handleError(error);
  }

  /// ✅ Gestion spécifique des erreurs Dio
  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Délai de connexion dépassé. Vérifiez votre connexion internet.';
      
      case DioExceptionType.sendTimeout:
        return 'Délai d\'envoi dépassé. Réessayez plus tard.';
      
      case DioExceptionType.receiveTimeout:
        return 'Délai de réception dépassé. Le serveur met trop de temps à répondre.';
      
      case DioExceptionType.badResponse:
        return _handleHttpError(error);
      
      case DioExceptionType.cancel:
        return 'Requête annulée';
      
      case DioExceptionType.connectionError:
        return 'Erreur de connexion. Vérifiez votre connexion internet.';
      
      case DioExceptionType.badCertificate:
        return 'Certificat SSL invalide';
      
      case DioExceptionType.unknown:
        return 'Erreur de connexion inconnue';
    }
  }

  /// ✅ Gestion des erreurs HTTP
  String _handleHttpError(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    // Essayer d'extraire le message d'erreur du serveur
    String? serverMessage;
    if (data is Map<String, dynamic>) {
      serverMessage = data['error'] ?? data['message'] ?? data['detail'];
    } else if (data is String) {
      serverMessage = data;
    }

    switch (statusCode) {
      case 400:
        return serverMessage ?? 'Requête invalide';
      case 401:
        return serverMessage ?? 'Session expirée. Veuillez vous reconnecter.';
      case 403:
        return serverMessage ?? 'Accès refusé';
      case 404:
        return serverMessage ?? 'Ressource non trouvée';
      case 409:
        return serverMessage ?? 'Conflit de données';
      case 422:
        return serverMessage ?? 'Données invalides';
      case 429:
        return 'Trop de tentatives. Réessayez plus tard.';
      case 500:
        return 'Erreur serveur. Réessayez plus tard.';
      case 502:
        return 'Serveur temporairement indisponible';
      case 503:
        return 'Service temporairement indisponible';
      default:
        return serverMessage ?? 'Erreur serveur (${statusCode ?? 'inconnue'})';
    }
  }

  /// ✅ Codes d'erreur spécifiques ESSIVI
  String getEssiviErrorMessage(String? code) {
    switch (code) {
      case 'INVALID_CREDENTIALS':
        return 'Identifiants invalides';
      case 'ACCOUNT_LOCKED':
        return 'Compte verrouillé temporairement';
      case 'ACCOUNT_DISABLED':
        return 'Compte désactivé';
      case 'PASSWORD_EXPIRED':
        return 'Mot de passe expiré';
      case 'OTP_REQUIRED':
        return 'Code de vérification requis';
      case 'OTP_INVALID':
        return 'Code de vérification invalide';
      case 'OTP_EXPIRED':
        return 'Code de vérification expiré';
      case 'SESSION_EXPIRED':
        return 'Session expirée';
      case 'NO_CONNECTION':
        return 'Pas de connexion internet';
      case 'SERVER_ERROR':
        return 'Erreur serveur';
      case 'VALIDATION_ERROR':
        return 'Erreur de validation des données';
      default:
        return code ?? 'Erreur inconnue';
    }
  }

  /// ✅ Vérifier si l'erreur nécessite une reconnexion
  static bool requiresReauth(dynamic error) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      return statusCode == 401;
    }
    return false;
  }

  /// ✅ Extraire le code d'erreur
  static String? getErrorCode(dynamic error) {
    if (error is DioException && error.response?.data is Map<String, dynamic>) {
      final data = error.response!.data as Map<String, dynamic>;
      return data['code'] as String?;
    }
    return null;
  }

  /// ✅ Logger les erreurs en mode debug
  static void logError(String context, dynamic error, [StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('🚨 ERROR [$context]: $error');
      if (stackTrace != null) {
        print('📍 STACK TRACE: $stackTrace');
      }
    }
  }
}

/// ✅ Extension pour faciliter la gestion d'erreurs
extension ErrorHandlerExtension on dynamic {
  String get errorMessage => ErrorHandler.instance.handleError(this);
  bool get requiresReauth => ErrorHandler.requiresReauth(this);
  String? get errorCode => ErrorHandler.getErrorCode(this);
}