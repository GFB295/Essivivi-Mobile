import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/tour_provider.dart';
import '../widgets/custom_button.dart';

class TourScreen extends StatefulWidget {
  const TourScreen({super.key});

  @override
  State<TourScreen> createState() => _TourScreenState();
}

class _TourScreenState extends State<TourScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      if (authProvider.currentAgent != null) {
        context.read<TourProvider>().initialize(authProvider.currentAgent!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Tournées'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Consumer2<AuthProvider, TourProvider>(
        builder: (context, authProvider, tourProvider, child) {
          if (tourProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Statut de la tournée
                Card(
                  color: tourProvider.isOnTour ? Colors.green[50] : Colors.orange[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              tourProvider.isOnTour ? Icons.play_circle : Icons.pause_circle,
                              color: tourProvider.isOnTour ? Colors.green : Colors.orange,
                              size: 30,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              tourProvider.isOnTour ? 'Tournée en cours' : 'Aucune tournée active',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: tourProvider.isOnTour ? Colors.green[700] : Colors.orange[700],
                              ),
                            ),
                          ],
                        ),
                        if (tourProvider.isOnTour && tourProvider.currentTour != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Démarrée à: ${_formatTime(tourProvider.currentTour!.startTime)}',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          if (tourProvider.currentPosition != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Position: ${tourProvider.currentPosition!.latitude.toStringAsFixed(4)}, ${tourProvider.currentPosition!.longitude.toStringAsFixed(4)}',
                              style: TextStyle(color: Colors.grey[600], fontSize: 12),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Statistiques de la tournée
                const Text(
                  'Statistiques de la tournée',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.local_shipping,
                        title: 'Livraisons',
                        value: '${tourProvider.todayDeliveryCount}',
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.inventory,
                        title: 'Quantité',
                        value: '${tourProvider.todayTotalQuantity}L',
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.attach_money,
                        title: 'Montant',
                        value: '${tourProvider.todayTotalAmount.toStringAsFixed(0)} FCFA',
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatCard(
                        icon: Icons.access_time,
                        title: 'Durée',
                        value: _formatDuration(tourProvider.currentTour?.duration ?? Duration.zero),
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // Actions
                if (!tourProvider.isOnTour) ...[
                  CustomButton(
                    text: 'Démarrer une tournée',
                    icon: Icons.play_arrow,
                    backgroundColor: Colors.green,
                    onPressed: () async {
                      final success = await tourProvider.startTour(authProvider.currentAgent!.id);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success ? 'Tournée démarrée avec succès' : 'Erreur lors du démarrage de la tournée',
                            ),
                            backgroundColor: success ? Colors.green : Colors.red,
                          ),
                        );
                      }
                    },
                  ),
                ] else ...[
                  CustomButton(
                    text: 'Terminer la tournée',
                    icon: Icons.stop,
                    backgroundColor: Colors.red,
                    onPressed: () async {
                      final confirmed = await _showConfirmDialog(
                        'Terminer la tournée',
                        'Êtes-vous sûr de vouloir terminer la tournée actuelle ?',
                      );
                      if (confirmed == true) {
                        final success = await tourProvider.endTour();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                success ? 'Tournée terminée avec succès' : 'Erreur lors de la fin de la tournée',
                              ),
                              backgroundColor: success ? Colors.green : Colors.red,
                            ),
                          );
                        }
                      }
                    },
                  ),
                ],

                const SizedBox(height: 20),

                // Livraisons du jour
                if (tourProvider.todayDeliveries.isNotEmpty) ...[
                  const Text(
                    'Livraisons du jour',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: tourProvider.todayDeliveries.length,
                    itemBuilder: (context, index) {
                      final delivery = tourProvider.todayDeliveries[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue,
                            child: Text('${index + 1}'),
                          ),
                          title: Text('Client: ${delivery.clientName}'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Quantité: ${delivery.totalQuantity}L'),
                              Text('Montant: ${delivery.amountReceived} FCFA'),
                              Text('Heure: ${_formatTime(delivery.deliveryTime)}'),
                            ],
                          ),
                          trailing: Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          ),
                        ),
                      );
                    },
                  ),
                ],

                // Message si aucune livraison
                if (tourProvider.todayDeliveries.isEmpty) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 48,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Aucune livraison aujourd\'hui',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tourProvider.isOnTour 
                              ? 'Commencez votre première livraison !'
                              : 'Démarrez une tournée pour commencer',
                            style: TextStyle(
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                // Erreur
                if (tourProvider.error != null) ...[
                  const SizedBox(height: 20),
                  Card(
                    color: Colors.red[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.red[700]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tourProvider.error!,
                              style: TextStyle(color: Colors.red[700]),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: tourProvider.clearError,
                            color: Colors.red[700],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    return '${hours}h ${minutes}m';
  }

  Future<bool?> _showConfirmDialog(String title, String content) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }
}