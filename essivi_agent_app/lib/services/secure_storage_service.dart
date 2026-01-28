import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// ✅ Service moderne pour la gestion sécurisée du stockage
/// Compatible avec Flutter Web et Mobile
class SecureStorageService {
  static SecureStorageService? _instance;
  static SecureStorageService get instance => _instance ??= SecureStorageService._();

  SecureStorageService._();

  // ✅ Configuration moderne et compatible multi-plateforme
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
      sharedPreferencesName: 'essivi_secure_prefs',
      preferencesKeyPrefix: 'essivi_',
    ),
    iOptions: IOSOptions(
      groupId: 'group.com.essivi.agent',
      accountName: 'essivi_agent_account',
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
    lOptions: LinuxOptions(),
    wOptions: WindowsOptions(
      useBackwardCompatibility: false,
    ),
    webOptions: WebOptions(
      dbName: 'essivi_secure_storage',
      publicKey: 'essivi_storage_key_v2',
    ),
  );

  // ✅ Clés de stockage standardisées
  static const String _keyAuthToken = 'auth_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyUserData = 'user_data';
  static const String _keyAgentData = 'agent_data';
  static const String _keyAppSettings = 'app_settings';
  static const String _keyLastSync = 'last_sync';
  static const String _keyOfflineData = 'offline_data';

  // ✅ Gestion des tokens d'authentification
  Future<String?> getAuthToken() async {
    try {
      return await _storage.read(key: _keyAuthToken);
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lecture token auth: $e');
      }
      return null;
    }
  }

  Future<bool> setAuthToken(String token) async {
    try {
      await _storage.write(key: _keyAuthToken, value: token);
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur écriture token auth: $e');
      }
      return false;
    }
  }

  Future<String?> getRefreshToken() async {
    try {
      return await _storage.read(key: _keyRefreshToken);
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lecture refresh token: $e');
      }
      return null;
    }
  }

  Future<bool> setRefreshToken(String token) async {
    try {
      await _storage.write(key: _keyRefreshToken, value: token);
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur écriture refresh token: $e');
      }
      return false;
    }
  }

  // ✅ Gestion des données utilisateur
  Future<Map<String, dynamic>?> getUserData() async {
    try {
      final data = await _storage.read(key: _keyUserData);
      if (data != null) {
        return jsonDecode(data) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lecture données utilisateur: $e');
      }
      return null;
    }
  }

  Future<bool> setUserData(Map<String, dynamic> userData) async {
    try {
      await _storage.write(key: _keyUserData, value: jsonEncode(userData));
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur écriture données utilisateur: $e');
      }
      return false;
    }
  }

  // ✅ Gestion des données agent
  Future<Map<String, dynamic>?> getAgentData() async {
    try {
      final data = await _storage.read(key: _keyAgentData);
      if (data != null) {
        return jsonDecode(data) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lecture données agent: $e');
      }
      return null;
    }
  }

  Future<bool> setAgentData(Map<String, dynamic> agentData) async {
    try {
      await _storage.write(key: _keyAgentData, value: jsonEncode(agentData));
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur écriture données agent: $e');
      }
      return false;
    }
  }

  // ✅ Gestion des paramètres de l'application
  Future<Map<String, dynamic>?> getAppSettings() async {
    try {
      final data = await _storage.read(key: _keyAppSettings);
      if (data != null) {
        return jsonDecode(data) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lecture paramètres app: $e');
      }
      return null;
    }
  }

  Future<bool> setAppSettings(Map<String, dynamic> settings) async {
    try {
      await _storage.write(key: _keyAppSettings, value: jsonEncode(settings));
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur écriture paramètres app: $e');
      }
      return false;
    }
  }

  // ✅ Gestion de la synchronisation
  Future<DateTime?> getLastSyncTime() async {
    try {
      final data = await _storage.read(key: _keyLastSync);
      if (data != null) {
        return DateTime.tryParse(data);
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lecture dernière sync: $e');
      }
      return null;
    }
  }

  Future<bool> setLastSyncTime(DateTime syncTime) async {
    try {
      await _storage.write(key: _keyLastSync, value: syncTime.toIso8601String());
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur écriture dernière sync: $e');
      }
      return false;
    }
  }

  // ✅ Gestion des données hors ligne
  Future<List<Map<String, dynamic>>?> getOfflineData() async {
    try {
      final data = await _storage.read(key: _keyOfflineData);
      if (data != null) {
        final decoded = jsonDecode(data);
        if (decoded is List) {
          return decoded.cast<Map<String, dynamic>>();
        }
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lecture données hors ligne: $e');
      }
      return null;
    }
  }

  Future<bool> setOfflineData(List<Map<String, dynamic>> offlineData) async {
    try {
      await _storage.write(key: _keyOfflineData, value: jsonEncode(offlineData));
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur écriture données hors ligne: $e');
      }
      return false;
    }
  }

  Future<bool> addOfflineData(Map<String, dynamic> data) async {
    try {
      final existingData = await getOfflineData() ?? <Map<String, dynamic>>[];
      existingData.add(data);
      return await setOfflineData(existingData);
    } catch (e) {
      if (kDebugMode) {
        print('Erreur ajout données hors ligne: $e');
      }
      return false;
    }
  }

  // ✅ Méthodes utilitaires
  Future<bool> hasAuthToken() async {
    try {
      final token = await getAuthToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<bool> isAuthenticated() async {
    try {
      final hasToken = await hasAuthToken();
      final userData = await getUserData();
      return hasToken && userData != null;
    } catch (e) {
      return false;
    }
  }

  // ✅ Nettoyage des données d'authentification
  Future<bool> clearAuthData() async {
    try {
      await Future.wait([
        _storage.delete(key: _keyAuthToken),
        _storage.delete(key: _keyRefreshToken),
        _storage.delete(key: _keyUserData),
        _storage.delete(key: _keyAgentData),
      ]);
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur nettoyage données auth: $e');
      }
      return false;
    }
  }

  // ✅ Nettoyage complet
  Future<bool> clearAllData() async {
    try {
      await _storage.deleteAll();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur nettoyage complet: $e');
      }
      return false;
    }
  }

  // ✅ Vérification de la disponibilité du stockage sécurisé
  Future<bool> isStorageAvailable() async {
    try {
      // Test d'écriture/lecture
      const testKey = 'storage_test';
      const testValue = 'test_value';

      await _storage.write(key: testKey, value: testValue);
      final readValue = await _storage.read(key: testKey);
      await _storage.delete(key: testKey);

      return readValue == testValue;
    } catch (e) {
      if (kDebugMode) {
        print('Stockage sécurisé non disponible: $e');
      }
      return false;
    }
  }

  // ✅ Migration des données (si nécessaire)
  Future<bool> migrateData() async {
    try {
      // Vérifier s'il y a des données à migrer depuis l'ancienne version
      final oldKeys = await _storage.readAll();

      // Logique de migration si nécessaire
      // Par exemple, renommer des clés, convertir des formats, etc.

      if (kDebugMode) {
        print('Migration des données terminée. ${oldKeys.length} clés trouvées.');
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Erreur lors de la migration: $e');
      }
      return false;
    }
  }

  // ✅ Obtenir des informations de debug
  Future<Map<String, dynamic>> getDebugInfo() async {
    if (!kDebugMode) return {};

    try {
      final allKeys = await _storage.readAll();
      return {
        'total_keys': allKeys.length,
        'has_auth_token': await hasAuthToken(),
        'is_authenticated': await isAuthenticated(),
        'storage_available': await isStorageAvailable(),
        'keys': allKeys.keys.toList(),
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }
}
