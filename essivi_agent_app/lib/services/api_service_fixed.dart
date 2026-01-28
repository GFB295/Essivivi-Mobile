import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/agent.dart';
import '../models/delivery.dart';
import '../models/client.dart';
import '../models/tour.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:5000/api';
  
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
      dbName: 'essivi_secure_storage',
      publicKey: 'essivi_public_key',
    ),
  );
  
  late Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) {
        return status != null && status < 500;
      },
    ));

    // ✅ Configuration moderne des intercepteurs Dio
    _dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final token = await _storage.read(key: 'auth_token');
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            handler.next(options);
          } catch (e) {
            // En cas d'erreur de lecture du token, continuer sans token
            handler.next(options);
          }
        },
        onResponse: (response, handler) {
          // Log des réponses réussies en mode debug
          if (response.statusCode == 200) {
            print('✅ API Success: ${response.requestOptions.path}');
          }
          handler.next(response);
        },
        onError: (error, handler) async {
          print('❌ API Error: ${error.requestOptions.path} - ${error.response?.statusCode}');
          
          if (error.response?.statusCode == 401) {
            // Token expiré ou invalide
            await _clearAuthData();
            
            // Créer une erreur personnalisée pour la gestion côté UI
            final customError = DioException(
              requestOptions: error.requestOptions,
              response: error.response,
              type: DioExceptionType.badResponse,
              error: 'Session expirée. Veuillez vous reconnecter.',
            );
            handler.next(customError);
          } else if (error.response?.statusCode == 403) {
            // Accès refusé
            final customError = DioException(
              requestOptions: error.requestOptions,
              response: error.response,
              type: DioExceptionType.badResponse,
              error: 'Accès refusé. Permissions insuffisantes.',
            );
            handler.next(customError);
          } else {
            handler.next(error);
          }
        },
      ),
    );

    // ✅ Intercepteur de logging moderne (optionnel, pour debug)
    if (const bool.fromEnvironment('dart.vm.product') == false) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: false,
          responseHeader: false,
          error: true,
          logPrint: (obj) => print('🌐 Dio: $obj'),
        ),
      );
    }
  }

  // ✅ Méthode privée pour nettoyer les données d'authentification
  Future<void> _clearAuthData() async {
    try {
      await _storage.delete(key: 'auth_token');
      await _storage.delete(key: 'refresh_token');
      await _storage.delete(key: 'agent_data');
      await _storage.delete(key: 'user_data');
    } catch (e) {
      print('Erreur lors du nettoyage des données: $e');
    }
  }

  // ✅ Gestion moderne des erreurs avec types spécifiques
  String _handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return 'Délai de connexion dépassé. Vérifiez votre connexion internet.';
        case DioExceptionType.sendTimeout:
          return 'Délai d\'envoi dépassé. Vérifiez votre connexion internet.';
        case DioExceptionType.receiveTimeout:
          return 'Délai de réception dépassé. Vérifiez votre connexion internet.';
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final message = error.response?.data?['error'] ?? error.response?.data?['message'];
          
          switch (statusCode) {
            case 400:
              return message ?? 'Données invalides.';
            case 401:
              return 'Session expirée. Veuillez vous reconnecter.';
            case 403:
              return 'Accès refusé. Permissions insuffisantes.';
            case 404:
              return 'Ressource non trouvée.';
            case 422:
              return message ?? 'Données de validation incorrectes.';
            case 429:
              return 'Trop de requêtes. Veuillez patienter.';
            default:
              return message ?? 'Erreur serveur (${statusCode}).';
          }
        case DioExceptionType.cancel:
          return 'Requête annulée.';
        case DioExceptionType.connectionError:
          return 'Erreur de connexion. Vérifiez votre connexion internet.';
        case DioExceptionType.unknown:
          return 'Erreur inconnue: ${error.message}';
        default:
          return 'Erreur de communication avec le serveur.';
      }
    }
    return error.toString();
  }

  // ✅ Authentification moderne avec gestion d'erreurs améliorée
  Future<Map<String, dynamic>> login(String phone, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'phone': phone,
        'password': password,
      });

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        
        // Stocker les tokens de manière sécurisée
        if (data['access_token'] != null) {
          await _storage.write(key: 'auth_token', value: data['access_token']);
        }
        if (data['refresh_token'] != null) {
          await _storage.write(key: 'refresh_token', value: data['refresh_token']);
        }
        
        // Stocker les données utilisateur
        if (data['user'] != null) {
          await _storage.write(key: 'user_data', value: jsonEncode(data['user']));
        }
        if (data['agent'] != null) {
          await _storage.write(key: 'agent_data', value: jsonEncode(data['agent']));
        }
        
        return data;
      }
      throw Exception('Réponse invalide du serveur');
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  // ✅ Déconnexion moderne
  Future<void> logout() async {
    try {
      // Tenter de notifier le serveur de la déconnexion
      await _dio.post('/auth/logout').timeout(
        const Duration(seconds: 5),
        onTimeout: () => Response(
          requestOptions: RequestOptions(path: '/auth/logout'),
          statusCode: 200,
        ),
      );
    } catch (e) {
      // Ignorer les erreurs de déconnexion serveur
      print('Erreur lors de la déconnexion serveur: $e');
    } finally {
      // Toujours nettoyer les données locales
      await _clearAuthData();
    }
  }

  // ✅ Rafraîchissement automatique du token
  Future<bool> refreshToken() async {
    try {
      final refreshToken = await _storage.read(key: 'refresh_token');
      if (refreshToken == null) return false;

      final response = await _dio.post('/auth/refresh', data: {
        'refresh_token': refreshToken,
      });

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        if (data['access_token'] != null) {
          await _storage.write(key: 'auth_token', value: data['access_token']);
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Erreur lors du rafraîchissement du token: $e');
      return false;
    }
  }

  // ✅ Changement de mot de passe moderne
  Future<Map<String, dynamic>> changePassword(String currentPassword, String newPassword, String confirmPassword) async {
    try {
      final response = await _dio.post('/auth/change-password', data: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'confirm_password': confirmPassword,
      });

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Mot de passe modifié avec succès',
        };
      }
      
      throw Exception('Erreur lors du changement de mot de passe');
    } catch (e) {
      return {
        'success': false,
        'message': _handleError(e),
      };
    }
  }

  // ✅ Gestion du profil avec retry automatique
  Future<Map<String, dynamic>> getAgentProfile() async {
    try {
      final response = await _dio.get('/auth/me');
      
      if (response.statusCode == 200) {
        return response.data;
      }
      throw Exception('Erreur lors du chargement du profil');
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        // Tenter de rafraîchir le token
        final refreshed = await refreshToken();
        if (refreshed) {
          // Retry avec le nouveau token
          final retryResponse = await _dio.get('/auth/me');
          if (retryResponse.statusCode == 200) {
            return retryResponse.data;
          }
        }
      }
      throw Exception(_handleError(e));
    }
  }

  // ✅ Mise à jour du profil
  Future<Map<String, dynamic>> updateAgentProfile(Map<String, dynamic> profileData) async {
    try {
      final response = await _dio.put('/mobile/profile/update', data: profileData);
      
      if (response.statusCode == 200) {
        return response.data;
      }
      throw Exception('Erreur lors de la mise à jour du profil');
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  // ✅ Mise à jour de localisation avec validation
  Future<bool> updateLocation(double latitude, double longitude) async {
    try {
      // Validation des coordonnées
      if (latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180) {
        throw Exception('Coordonnées GPS invalides');
      }

      final response = await _dio.post('/mobile/location/update', data: {
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': DateTime.now().toIso8601String(),
      });
      
      return response.statusCode == 200;
    } catch (e) {
      print('Erreur mise à jour localisation: ${_handleError(e)}');
      return false;
    }
  }

  // ✅ Mise à jour du statut
  Future<bool> updateStatus({bool? isAvailable, bool? isOnDuty}) async {
    try {
      final data = <String, dynamic>{
        'timestamp': DateTime.now().toIso8601String(),
      };
      
      if (isAvailable != null) data['is_available'] = isAvailable;
      if (isOnDuty != null) data['is_on_duty'] = isOnDuty;
      
      final response = await _dio.post('/mobile/status/update', data: data);
      return response.statusCode == 200;
    } catch (e) {
      print('Erreur mise à jour statut: ${_handleError(e)}');
      return false;
    }
  }

  // ✅ Gestion des tournées
  Future<Tour> startTour(double latitude, double longitude) async {
    try {
      final response = await _dio.post('/tours/start', data: {
        'start_latitude': latitude,
        'start_longitude': longitude,
        'start_time': DateTime.now().toIso8601String(),
      });
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return Tour.fromJson(response.data);
      }
      throw Exception('Erreur lors du démarrage de la tournée');
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<Tour> endTour(String tourId, double latitude, double longitude) async {
    try {
      final response = await _dio.post('/tours/$tourId/end', data: {
        'end_latitude': latitude,
        'end_longitude': longitude,
        'end_time': DateTime.now().toIso8601String(),
      });
      
      if (response.statusCode == 200) {
        return Tour.fromJson(response.data);
      }
      throw Exception('Erreur lors de la fin de la tournée');
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<Tour?> getCurrentTour() async {
    try {
      final response = await _dio.get('/tours/current');
      
      if (response.statusCode == 200 && response.data != null) {
        return Tour.fromJson(response.data);
      }
      return null;
    } catch (e) {
      print('Erreur récupération tournée courante: ${_handleError(e)}');
      return null;
    }
  }

  // ✅ Gestion des livraisons
  Future<Delivery> createDelivery(Delivery delivery) async {
    try {
      final response = await _dio.post('/deliveries', data: delivery.toJson());
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return Delivery.fromJson(response.data);
      }
      throw Exception('Erreur lors de l\'enregistrement de la livraison');
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<List<Delivery>> getDeliveries({
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) {
        queryParams['end_date'] = endDate.toIso8601String();
      }

      final response = await _dio.get('/deliveries', queryParameters: queryParams);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['deliveries'] is List) {
          final List<dynamic> deliveriesData = data['deliveries'];
          return deliveriesData.map((json) => Delivery.fromJson(json)).toList();
        }
      }
      throw Exception('Format de réponse invalide');
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  // ✅ Gestion des clients
  Future<List<Client>> getClients({String? search}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final response = await _dio.get('/clients', queryParameters: queryParams);
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['clients'] is List) {
          final List<dynamic> clientsData = data['clients'];
          return clientsData.map((json) => Client.fromJson(json)).toList();
        }
      }
      throw Exception('Format de réponse invalide');
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<Client> createClient(Client client) async {
    try {
      final response = await _dio.post('/clients', data: client.toJson());
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return Client.fromJson(response.data);
      }
      throw Exception('Erreur lors de la création du client');
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  // ✅ Upload de fichiers moderne
  Future<String> uploadFile(File file, String type) async {
    try {
      // Vérifier la taille du fichier (max 10MB)
      final fileSize = await file.length();
      if (fileSize > 10 * 1024 * 1024) {
        throw Exception('Fichier trop volumineux (max 10MB)');
      }

      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        ),
        'type': type,
        'timestamp': DateTime.now().toIso8601String(),
      });

      final response = await _dio.post(
        '/upload',
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );
      
      if (response.statusCode == 200 && response.data['file_url'] != null) {
        return response.data['file_url'];
      }
      throw Exception('Erreur lors de l\'upload du fichier');
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  // ✅ Synchronisation des données hors ligne
  Future<List<Delivery>> syncPendingDeliveries(List<Delivery> deliveries) async {
    try {
      final response = await _dio.post('/deliveries/sync', data: {
        'deliveries': deliveries.map((d) => d.toJson()).toList(),
        'sync_timestamp': DateTime.now().toIso8601String(),
      });
      
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['synced_deliveries'] is List) {
          final List<dynamic> syncedData = data['synced_deliveries'];
          return syncedData.map((json) => Delivery.fromJson(json)).toList();
        }
      }
      throw Exception('Format de réponse invalide');
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  // ✅ Statistiques du dashboard
  Future<Map<String, dynamic>> getDashboardStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) {
        queryParams['end_date'] = endDate.toIso8601String();
      }

      final response = await _dio.get('/mobile/stats/dashboard', queryParameters: queryParams);
      
      if (response.statusCode == 200) {
        return response.data;
      }
      throw Exception('Erreur lors du chargement des statistiques');
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  // ✅ Test de connectivité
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

  // ✅ Vérification de la version de l'API
  Future<Map<String, dynamic>> getApiVersion() async {
    try {
      final response = await _dio.get('/mobile/version');
      
      if (response.statusCode == 200) {
        return response.data;
      }
      throw Exception('Erreur lors de la vérification de version');
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  // ✅ Méthode utilitaire pour vérifier l'état de l'authentification
  Future<bool> isAuthenticated() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // ✅ Méthode pour obtenir les informations utilisateur stockées
  Future<Map<String, dynamic>?> getStoredUserData() async {
    try {
      final userData = await _storage.read(key: 'user_data');
      if (userData != null) {
        return jsonDecode(userData);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ✅ Méthode pour obtenir les informations agent stockées
  Future<Map<String, dynamic>?> getStoredAgentData() async {
    try {
      final agentData = await _storage.read(key: 'agent_data');
      if (agentData != null) {
        return jsonDecode(agentData);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}