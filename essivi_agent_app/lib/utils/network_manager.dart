import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// ✅ Gestionnaire de connectivité réseau moderne
class NetworkManager {
  static NetworkManager? _instance;
  static NetworkManager get instance => _instance ??= NetworkManager._();

  NetworkManager._();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  bool _isConnected = true;
  ConnectivityResult _connectionType = ConnectivityResult.none;

  final StreamController<bool> _connectionController = StreamController<bool>.broadcast();
  final StreamController<ConnectivityResult> _connectionTypeController = StreamController<ConnectivityResult>.broadcast();

  // Getters
  bool get isConnected => _isConnected;
  ConnectivityResult get connectionType => _connectionType;
  Stream<bool> get connectionStream => _connectionController.stream;
  Stream<ConnectivityResult> get connectionTypeStream => _connectionTypeController.stream;

  /// Initialise le gestionnaire de réseau
  Future<void> initialize() async {
    try {
      // Vérifier l'état initial de la connectivité
      final List<ConnectivityResult> results = await _connectivity.checkConnectivity();
      _updateConnectionStatus(results);

      // Écouter les changements de connectivité
      _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
        _updateConnectionStatus,
        onError: (error) {
          if (kDebugMode) {
            print('NetworkManager: Erreur écoute connectivité - $error');
          }
        },
      );

      if (kDebugMode) {
        print('NetworkManager: Initialisé - Connecté: $_isConnected, Type: $_connectionType');
      }
    } catch (e) {
      if (kDebugMode) {
        print('NetworkManager: Erreur initialisation - $e');
      }
    }
  }

  /// Met à jour l'état de la connectivité
  void _updateConnectionStatus(List<ConnectivityResult> results) {
    final ConnectivityResult result = results.isNotEmpty ? results.first : ConnectivityResult.none;

    final bool wasConnected = _isConnected;
    final ConnectivityResult previousType = _connectionType;

    _connectionType = result;
    _isConnected = result != ConnectivityResult.none;

    // Notifier les changements
    if (wasConnected != _isConnected) {
      _connectionController.add(_isConnected);

      if (kDebugMode) {
        print('NetworkManager: Changement connectivité - ${_isConnected ? 'Connecté' : 'Déconnecté'}');
      }
    }

    if (previousType != _connectionType) {
      _connectionTypeController.add(_connectionType);

      if (kDebugMode) {
        print('NetworkManager: Changement type connexion - $_connectionType');
      }
    }
  }

  /// Vérifie si la connexion est disponible
  Future<bool> checkConnection() async {
    try {
      final List<ConnectivityResult> results = await _connectivity.checkConnectivity();
      _updateConnectionStatus(results);
      return _isConnected;
    } catch (e) {
      if (kDebugMode) {
        print('NetworkManager: Erreur vérification connexion - $e');
      }
      return false;
    }
  }

  /// Obtient le type de connexion sous forme de chaîne
  String getConnectionTypeString() {
    switch (_connectionType) {
      case ConnectivityResult.wifi:
        return 'WiFi';
      case ConnectivityResult.mobile:
        return 'Mobile';
      case ConnectivityResult.ethernet:
        return 'Ethernet';
      case ConnectivityResult.bluetooth:
        return 'Bluetooth';
      case ConnectivityResult.vpn:
        return 'VPN';
      case ConnectivityResult.other:
        return 'Autre';
      case ConnectivityResult.none:
        return 'Aucune';
      default:
        return 'Inconnue';
    }
  }

  /// Vérifie si la connexion est de bonne qualité
  bool isGoodConnection() {
    switch (_connectionType) {
      case ConnectivityResult.wifi:
      case ConnectivityResult.ethernet:
        return true;
      case ConnectivityResult.mobile:
        return true; // Assumons que la connexion mobile est acceptable
      case ConnectivityResult.bluetooth:
      case ConnectivityResult.vpn:
        return false; // Connexions potentiellement lentes
      case ConnectivityResult.other:
      case ConnectivityResult.none:
        return false;
      default:
        return false;
    }
  }

  /// Attend qu'une connexion soit disponible
  Future<bool> waitForConnection({Duration timeout = const Duration(seconds: 30)}) async {
    if (_isConnected) return true;

    final Completer<bool> completer = Completer<bool>();
    StreamSubscription<bool>? subscription;
    Timer? timer;

    // Timeout
    timer = Timer(timeout, () {
      if (!completer.isCompleted) {
        subscription?.cancel();
        completer.complete(false);
      }
    });

    // Écouter les changements de connectivité
    subscription = connectionStream.listen((isConnected) {
      if (isConnected && !completer.isCompleted) {
        timer?.cancel();
        subscription?.cancel();
        completer.complete(true);
      }
    });

    return completer.future;
  }

  /// Exécute une fonction quand la connexion est disponible
  Future<T?> executeWhenConnected<T>(
    Future<T> Function() function, {
    Duration timeout = const Duration(seconds: 30),
    T? defaultValue,
  }) async {
    if (!_isConnected) {
      final hasConnection = await waitForConnection(timeout: timeout);
      if (!hasConnection) {
        if (kDebugMode) {
          print('NetworkManager: Timeout - Pas de connexion disponible');
        }
        return defaultValue;
      }
    }

    try {
      return await function();
    } catch (e) {
      if (kDebugMode) {
        print('NetworkManager: Erreur exécution fonction - $e');
      }
      return defaultValue;
    }
  }

  /// Obtient des informations détaillées sur la connectivité
  Future<Map<String, dynamic>> getConnectionInfo() async {
    try {
      final List<ConnectivityResult> results = await _connectivity.checkConnectivity();

      return {
        'isConnected': _isConnected,
        'connectionType': _connectionType.toString(),
        'connectionTypeString': getConnectionTypeString(),
        'isGoodConnection': isGoodConnection(),
        'allResults': results.map((r) => r.toString()).toList(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'isConnected': false,
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// Nettoie les ressources
  void dispose() {
    _connectivitySubscription?.cancel();
    _connectionController.close();
    _connectionTypeController.close();

    if (kDebugMode) {
      print('NetworkManager: Ressources nettoyées');
    }
  }

  /// Redémarre le gestionnaire de réseau
  Future<void> restart() async {
    dispose();
    _instance = null;
    await NetworkManager.instance.initialize();
  }
}

/// ✅ Widget helper pour réagir aux changements de connectivité

class NetworkAwareWidget extends StatefulWidget {
  final Widget child;
  final Widget? offlineWidget;
  final Function(bool isConnected)? onConnectivityChanged;

  const NetworkAwareWidget({
    super.key,
    required this.child,
    this.offlineWidget,
    this.onConnectivityChanged,
  });

  @override
  State<NetworkAwareWidget> createState() => _NetworkAwareWidgetState();
}

class _NetworkAwareWidgetState extends State<NetworkAwareWidget> {
  late StreamSubscription<bool> _subscription;
  bool _isConnected = true;

  @override
  void initState() {
    super.initState();
    _isConnected = NetworkManager.instance.isConnected;

    _subscription = NetworkManager.instance.connectionStream.listen((isConnected) {
      if (mounted) {
        setState(() {
          _isConnected = isConnected;
        });
        widget.onConnectivityChanged?.call(isConnected);
      }
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isConnected && widget.offlineWidget != null) {
      return widget.offlineWidget!;
    }

    return widget.child;
  }
}

/// ✅ Widget de notification de connectivité
class ConnectivityBanner extends StatefulWidget {
  final Widget child;
  final String? offlineMessage;
  final Color? offlineColor;
  final Duration showDuration;

  const ConnectivityBanner({
    super.key,
    required this.child,
    this.offlineMessage,
    this.offlineColor,
    this.showDuration = const Duration(seconds: 3),
  });

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner> {
  late StreamSubscription<bool> _subscription;
  bool _isConnected = true;
  bool _showBanner = false;
  Timer? _bannerTimer;

  @override
  void initState() {
    super.initState();
    _isConnected = NetworkManager.instance.isConnected;

    _subscription = NetworkManager.instance.connectionStream.listen((isConnected) {
      if (mounted) {
        setState(() {
          _isConnected = isConnected;

          if (!isConnected) {
            _showBanner = true;
            _bannerTimer?.cancel();
          } else {
            // Masquer la bannière après un délai quand la connexion revient
            _bannerTimer = Timer(widget.showDuration, () {
              if (mounted) {
                setState(() {
                  _showBanner = false;
                });
              }
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    _bannerTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_showBanner && !_isConnected)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            color: widget.offlineColor ?? Colors.red,
            child: Row(
              children: [
                const Icon(Icons.wifi_off, color: Colors.white, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.offlineMessage ?? 'Pas de connexion internet',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        if (_showBanner && _isConnected)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            color: Colors.green,
            child: const Row(
              children: [
                Icon(Icons.wifi, color: Colors.white, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Connexion rétablie',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        Expanded(child: widget.child),
      ],
    );
  }
}
