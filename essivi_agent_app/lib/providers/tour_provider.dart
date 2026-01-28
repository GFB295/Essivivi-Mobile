import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../models/tour.dart';
import '../models/delivery.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';

class TourProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final DatabaseService _dbService = DatabaseService.instance;
  final LocationService _locationService = LocationService.instance;

  Tour? _currentTour;
  List<Delivery> _todayDeliveries = [];
  bool _isLoading = false;
  String? _error;
  Position? _currentPosition;

  Tour? get currentTour => _currentTour;
  List<Delivery> get todayDeliveries => _todayDeliveries;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Position? get currentPosition => _currentPosition;
  bool get isOnTour => _currentTour != null && _currentTour!.isActive;

  // Statistiques du jour
  int get todayDeliveryCount => _todayDeliveries.length;
  int get todayTotalQuantity => _todayDeliveries.fold(0, (sum, d) => sum + d.totalQuantity);
  double get todayTotalAmount => _todayDeliveries.fold(0.0, (sum, d) => sum + d.amountReceived);

  // Initialiser le provider
  Future<void> initialize(String agentId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Vérifier s'il y a une tournée active
      _currentTour = await _dbService.getCurrentTour(agentId);
      
      // Charger les livraisons du jour
      await _loadTodayDeliveries();
      
      // Obtenir la position actuelle
      _currentPosition = await _locationService.getCurrentPosition();
      
      // Démarrer le suivi GPS si en tournée
      if (isOnTour) {
        _startLocationTracking();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Démarrer une tournée
  Future<bool> startTour(String agentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Obtenir la position actuelle
      final position = await _locationService.getCurrentPosition();
      if (position == null) {
        _error = 'Impossible d\'obtenir la position GPS';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Créer une nouvelle tournée
      final tour = Tour(
        agentId: agentId,
        startTime: DateTime.now(),
        startLatitude: position.latitude,
        startLongitude: position.longitude,
      );

      // Sauvegarder localement
      final tourId = await _dbService.insertTour(tour);
      _currentTour = tour.copyWith(id: tourId);

      // Essayer de synchroniser avec le serveur
      try {
        final serverTour = await _apiService.startTour(
          position.latitude,
          position.longitude,
        );
        _currentTour = serverTour;
      } catch (e) {
        // Continuer en mode hors ligne
        print('Tournée démarrée en mode hors ligne: $e');
      }

      // Démarrer le suivi GPS
      _startLocationTracking();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Terminer une tournée
  Future<bool> endTour() async {
    if (_currentTour == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Obtenir la position actuelle
      final position = await _locationService.getCurrentPosition();
      
      // Mettre à jour la tournée
      final updatedTour = _currentTour!.copyWith(
        endTime: DateTime.now(),
        status: 'completed',
        endLatitude: position?.latitude,
        endLongitude: position?.longitude,
      );

      // Sauvegarder localement
      await _dbService.updateTour(updatedTour);

      // Essayer de synchroniser avec le serveur
      try {
        if (position != null) {
          await _apiService.endTour(
            _currentTour!.id!,
            position.latitude,
            position.longitude,
          );
        }
      } catch (e) {
        // Continuer en mode hors ligne
        print('Tournée terminée en mode hors ligne: $e');
      }

      // Arrêter le suivi GPS
      _locationService.stopLocationTracking();

      _currentTour = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Ajouter une livraison à la tournée
  Future<bool> addDelivery(Delivery delivery) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Sauvegarder localement
      final deliveryId = await _dbService.insertDelivery(delivery);
      final savedDelivery = delivery.copyWith(id: deliveryId);

      // Ajouter à la liste des livraisons du jour
      _todayDeliveries.insert(0, savedDelivery);

      // Essayer de synchroniser avec le serveur
      try {
        await _apiService.createDelivery(savedDelivery);
        // Marquer comme synchronisé
        await _dbService.markDeliveryAsSynced(deliveryId);
      } catch (e) {
        // Continuer en mode hors ligne
        print('Livraison sauvegardée en mode hors ligne: $e');
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Charger les livraisons du jour
  Future<void> _loadTodayDeliveries() async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    _todayDeliveries = await _dbService.getDeliveries(
      startDate: startOfDay,
      endDate: endOfDay,
    );
  }

  // Démarrer le suivi GPS
  void _startLocationTracking() {
    _locationService.startLocationTracking(
      onLocationUpdate: (Position position) {
        _currentPosition = position;
        notifyListeners();
      },
      onError: (String error) {
        _error = 'Erreur GPS: $error';
        notifyListeners();
      },
    );
  }

  // Vérifier si l'agent est proche d'un client
  bool isNearClient(double clientLat, double clientLng) {
    return _locationService.isNearClient(clientLat, clientLng);
  }

  // Obtenir les statistiques de la tournée actuelle
  Map<String, dynamic> getTourStats() {
    if (_currentTour == null) {
      return {
        'duration': Duration.zero,
        'deliveries': 0,
        'total_quantity': 0,
        'total_amount': 0.0,
      };
    }

    return {
      'duration': _currentTour!.duration ?? Duration.zero,
      'deliveries': todayDeliveryCount,
      'total_quantity': todayTotalQuantity,
      'total_amount': todayTotalAmount,
    };
  }

  // Synchroniser les données en attente
  Future<void> syncPendingData() async {
    try {
      final pendingDeliveries = await _dbService.getDeliveries(synced: false);
      
      if (pendingDeliveries.isNotEmpty) {
        final syncedDeliveries = await _apiService.syncPendingDeliveries(pendingDeliveries);
        
        // Marquer les livraisons comme synchronisées
        for (final delivery in syncedDeliveries) {
          await _dbService.markDeliveryAsSynced(delivery.id!);
        }
        
        // Recharger les livraisons du jour
        await _loadTodayDeliveries();
        notifyListeners();
      }
    } catch (e) {
      print('Erreur lors de la synchronisation: $e');
    }
  }

  // Effacer l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _locationService.stopLocationTracking();
    super.dispose();
  }
}