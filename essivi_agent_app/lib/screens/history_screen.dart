import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tour_provider.dart';
import '../models/delivery.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  List<Delivery> _filteredDeliveries = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(_filterDeliveries);
    _loadDeliveries();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadDeliveries() {
    final tourProvider = context.read<TourProvider>();
    setState(() {
      _filteredDeliveries = List.from(tourProvider.todayDeliveries);
      _filteredDeliveries.sort((a, b) => b.deliveryTime.compareTo(a.deliveryTime));
    });
  }

  void _filterDeliveries() {
    final tourProvider = context.read<TourProvider>();
    final query = _searchController.text.toLowerCase();
    
    setState(() {
      if (query.isEmpty) {
        _filteredDeliveries = List.from(tourProvider.todayDeliveries);
      } else {
        _filteredDeliveries = tourProvider.todayDeliveries.where((delivery) {
          return delivery.clientName.toLowerCase().contains(query) ||
                 delivery.clientPhone.toLowerCase().contains(query) ||
                 delivery.clientAddress.toLowerCase().contains(query);
        }).toList();
      }
      _filteredDeliveries.sort((a, b) => b.deliveryTime.compareTo(a.deliveryTime));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Aujourd\'hui', icon: Icon(Icons.today)),
            Tab(text: 'Cette semaine', icon: Icon(Icons.date_range)),
            Tab(text: 'Statistiques', icon: Icon(Icons.analytics)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTodayTab(),
          _buildWeekTab(),
          _buildStatsTab(),
        ],
      ),
    );
  }

  Widget _buildTodayTab() {
    return Consumer<TourProvider>(
      builder: (context, tourProvider, child) {
        return Column(
          children: [
            // Barre de recherche
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Rechercher une livraison...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
              ),
            ),

            // Résumé du jour
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Card(
                color: Colors.purple[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSummaryItem(
                        'Livraisons',
                        '${_filteredDeliveries.length}',
                        Icons.local_shipping,
                        Colors.purple,
                      ),
                      _buildSummaryItem(
                        'Quantité',
                        '${tourProvider.todayTotalQuantity}L',
                        Icons.water_drop,
                        Colors.blue,
                      ),
                      _buildSummaryItem(
                        'Montant',
                        '${tourProvider.todayTotalAmount.toStringAsFixed(0)} FCFA',
                        Icons.attach_money,
                        Colors.green,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Liste des livraisons
            Expanded(
              child: _filteredDeliveries.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: _filteredDeliveries.length,
                      itemBuilder: (context, index) {
                        final delivery = _filteredDeliveries[index];
                        return _buildDeliveryCard(delivery, index + 1);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWeekTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.date_range,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Historique hebdomadaire',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Fonctionnalité en cours de développement',
            style: TextStyle(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsTab() {
    return Consumer<TourProvider>(
      builder: (context, tourProvider, child) {
        final stats = tourProvider.getTourStats();
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Statistiques du jour',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Cartes de statistiques
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.2,
                children: [
                  _buildStatCard(
                    'Livraisons',
                    '${stats['deliveries']}',
                    Icons.local_shipping,
                    Colors.purple,
                  ),
                  _buildStatCard(
                    'Quantité',
                    '${stats['total_quantity']}L',
                    Icons.water_drop,
                    Colors.blue,
                  ),
                  _buildStatCard(
                    'Montant',
                    '${(stats['total_amount'] as double).toStringAsFixed(0)} FCFA',
                    Icons.attach_money,
                    Colors.green,
                  ),
                  _buildStatCard(
                    'Durée',
                    _formatDuration(stats['duration'] as Duration),
                    Icons.access_time,
                    Colors.orange,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Graphique simple (simulation)
              const Text(
                'Performance',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Livraisons par heure',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Simulation d'un graphique en barres
                      ..._buildHourlyChart(),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Moyennes
              const Text(
                'Moyennes',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildAverageRow(
                        'Quantité par livraison',
                        tourProvider.todayDeliveryCount > 0
                            ? '${(tourProvider.todayTotalQuantity / tourProvider.todayDeliveryCount).toStringAsFixed(1)}L'
                            : '0L',
                        Icons.water_drop,
                      ),
                      const Divider(),
                      _buildAverageRow(
                        'Montant par livraison',
                        tourProvider.todayDeliveryCount > 0
                            ? '${(tourProvider.todayTotalAmount / tourProvider.todayDeliveryCount).toStringAsFixed(0)} FCFA'
                            : '0 FCFA',
                        Icons.attach_money,
                      ),
                      const Divider(),
                      _buildAverageRow(
                        'Prix moyen par litre',
                        tourProvider.todayTotalQuantity > 0
                            ? '${(tourProvider.todayTotalAmount / tourProvider.todayTotalQuantity).toStringAsFixed(0)} FCFA/L'
                            : '0 FCFA/L',
                        Icons.trending_up,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryItem(String title, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryCard(Delivery delivery, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.purple,
          child: Text(
            '$index',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          delivery.clientName,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.water_drop, size: 16, color: Colors.blue),
                const SizedBox(width: 4),
                Text('${delivery.totalQuantity}L'),
                const SizedBox(width: 16),
                const Icon(Icons.attach_money, size: 16, color: Colors.green),
                const SizedBox(width: 4),
                Text('${delivery.amountReceived.toStringAsFixed(0)} FCFA'),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(_formatTime(delivery.deliveryTime)),
                const SizedBox(width: 16),
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    delivery.clientAddress,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(
          Icons.check_circle,
          color: Colors.green,
        ),
        onTap: () => _showDeliveryDetails(delivery),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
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

  List<Widget> _buildHourlyChart() {
    // Simulation de données horaires
    final hours = ['8h', '9h', '10h', '11h', '12h', '13h', '14h', '15h', '16h', '17h'];
    final deliveries = [0, 1, 2, 1, 0, 3, 2, 1, 0, 0]; // Données simulées
    
    return hours.asMap().entries.map((entry) {
      final hour = entry.value;
      final count = deliveries[entry.key];
      final maxCount = deliveries.reduce((a, b) => a > b ? a : b);
      final height = maxCount > 0 ? (count / maxCount) * 40.0 : 0.0;
      
      return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Row(
          children: [
            SizedBox(
              width: 30,
              child: Text(
                hour,
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Row(
                children: [
                  Container(
                    height: 20,
                    width: height,
                    decoration: BoxDecoration(
                      color: Colors.purple,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildAverageRow(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.purple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _searchController.text.isEmpty
                ? 'Aucune livraison aujourd\'hui'
                : 'Aucune livraison trouvée',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchController.text.isEmpty
                ? 'Vos livraisons apparaîtront ici'
                : 'Essayez avec d\'autres mots-clés',
            style: TextStyle(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  void _showDeliveryDetails(Delivery delivery) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Livraison - ${delivery.clientName}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Client', delivery.clientName, Icons.person),
              _buildDetailRow('Téléphone', delivery.clientPhone, Icons.phone),
              _buildDetailRow('Adresse', delivery.clientAddress, Icons.location_on),
              const Divider(),
              _buildDetailRow('Quantité', '${delivery.totalQuantity}L', Icons.water_drop),
              _buildDetailRow('Prix/L', '${delivery.pricePerLiter.toStringAsFixed(0)} FCFA', Icons.attach_money),
              _buildDetailRow('Montant', '${delivery.amountReceived.toStringAsFixed(0)} FCFA', Icons.payment),
              const Divider(),
              _buildDetailRow('Heure', _formatDateTime(delivery.deliveryTime), Icons.access_time),
              _buildDetailRow('Statut', delivery.status, Icons.check_circle),
              if (delivery.notes?.isNotEmpty == true) ...[
                const Divider(),
                _buildDetailRow('Notes', delivery.notes!, Icons.note),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} à ${_formatTime(dateTime)}';
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    return '${hours}h ${minutes}m';
  }
}