import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  static LocationService? _instance;
  static LocationService get instance => _instance ??= LocationService._();
  LocationService._();

  StreamSubscription<Position>? _positionStream;
  Position? _currentPosition;
  
  Position? get currentPosition => _currentPosition;

  // Vérifier et demander les permissions de localisation
  Future<bool> checkAndRequestPermissions() async {
    // Vérifier les permissions système
    final permission = await Permission.location.status;
    
    if (permission.isDenied) {
      final result = await Permission.location.request();
      if (result.isDenied) {
        return false;
      }
    }

    if (permission.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }

    // Vérifier les services de localisation
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    // Vérifier les permissions Geolocator
    LocationPermission geoPermission = await Geolocator.checkPermission();
    if (geoPermission == LocationPermission.denied) {
      geoPermission = await Geolocator.requestPermission();
      if (geoPermission == LocationPermission.denied) {
        return false;
      }
    }

    if (geoPermission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  // Obtenir la position actuelle
  Future<Position?> getCurrentPosition() async {
    try {
      final hasPermission = await checkAndRequestPermissions();
      if (!hasPermission) {
        throw Exception('Permissions de localisation refusées');
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      _currentPosition = position;
      return position;
    } catch (e) {
      print('Erreur lors de l\'obtention de la position: $e');
      return null;
    }
  }

  // Démarrer le suivi de position en temps réel
  Future<void> startLocationTracking({
    required Function(Position) onLocationUpdate,
    Function(String)? onError,
  }) async {
    try {
      final hasPermission = await checkAndRequestPermissions();
      if (!hasPermission) {
        onError?.call('Permissions de localisation refusées');
        return;
      }

      const locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Mise à jour tous les 10 mètres
      );

      _positionStream = Geolocator.getPositionStream(
        locationSettings: locationSettings,
      ).listen(
        (Position position) {
          _currentPosition = position;
          onLocationUpdate(position);
        },
        onError: (error) {
          onError?.call('Erreur de suivi GPS: $error');
        },
      );
    } catch (e) {
      onError?.call('Erreur lors du démarrage du suivi GPS: $e');
    }
  }

  // Arrêter le suivi de position
  void stopLocationTracking() {
    _positionStream?.cancel();
    _positionStream = null;
  }

  // Calculer la distance entre deux points
  double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }

  // Vérifier si l'agent est proche du client (pour validation de livraison)
  bool isNearClient(
    double clientLatitude,
    double clientLongitude, {
    double maxDistance = 50.0, // 50 mètres par défaut
  }) {
    if (_currentPosition == null) return false;

    final distance = calculateDistance(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      clientLatitude,
      clientLongitude,
    );

    return distance <= maxDistance;
  }

  // Obtenir l'adresse approximative à partir des coordonnées
  Future<String> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      // Note: Pour une implémentation complète, utiliser un service de géocodage inverse
      // comme Google Maps Geocoding API ou Nominatim
      return 'Lat: ${latitude.toStringAsFixed(6)}, Lng: ${longitude.toStringAsFixed(6)}';
    } catch (e) {
      return 'Adresse non disponible';
    }
  }

  // Nettoyer les ressources
  void dispose() {
    stopLocationTracking();
  }
}