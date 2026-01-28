import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tour_provider.dart';
import '../models/delivery.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final _searchController = TextEditingController();
  List<ClientInfo> _allClients = [];
  List<ClientInfo> _filteredClients = [];

  @override
  void initState() {
    super.initState();
    _loadClients();
    _searchController.addListener(_filterClients);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadClients() {
    final tourProvider = context.read<TourProvider>();
    final deliveries = tourProvider.todayDeliveries;
    
    // Grouper les livraisons par client
    final Map<String, ClientInfo> clientsMap = {};
    
    for (final delivery in deliveries) {
      final key = '${delivery.clientName}_${delivery.clientPhone}';
      if (clientsMap.containsKey(key)) {
        clientsMap[key]!.addDelivery(delivery);
      } else {
        clientsMap[key] = ClientInfo.fromDelivery(delivery);
      }
    }
    
    setState(() {
      _allClients = clientsMap.values.toList();
      _allClients.sort((a, b) => a.name.compareTo(b.name));
      _filteredClients = List.from(_allClients);
    });
  }

  void _filterClients() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredClients = List.from(_allClients);
      } else {
        _filteredClients = _allClients.where((client) {
          return client.name.toLowerCase().contains(query) ||
                 client.phone.toLowerCase().contains(query) ||
                 client.address.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clients'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un client...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
          ),

          // Statistiques
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.people,
                    title: 'Total Clients',
                    value: '${_allClients.length}',
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.local_shipping,
                    title: 'Livraisons',
                    value: '${_allClients.fold<int>(0, (sum, client) => sum + client.deliveryCount)}',
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Liste des clients
          Expanded(
            child: _filteredClients.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: _filteredClients.length,
                    itemBuilder: (context, index) {
                      final client = _filteredClients[index];
                      return _buildClientCard(client);
                    },
                  ),
          ),
        ],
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
          children: [
            Icon(icon, size: 24, color: color),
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
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientCard(ClientInfo client) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Colors.orange,
          child: Text(
            client.name.substring(0, 1).toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          client.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.phone, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(client.phone),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    client.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${client.deliveryCount}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const Text(
              'livraisons',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Statistiques du client
                Row(
                  children: [
                    Expanded(
                      child: _buildClientStat(
                        'Quantité Total',
                        '${client.totalQuantity}L',
                        Icons.water_drop,
                        Colors.blue,
                      ),
                    ),
                    Expanded(
                      child: _buildClientStat(
                        'Montant Total',
                        '${client.totalAmount.toStringAsFixed(0)} FCFA',
                        Icons.attach_money,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Dernières livraisons
                const Text(
                  'Dernières livraisons:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                
                ...client.deliveries.take(3).map((delivery) => Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 16,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 8),
                      Text('${delivery.totalQuantity}L'),
                      const SizedBox(width: 8),
                      Text('•'),
                      const SizedBox(width: 8),
                      Text('${delivery.amountReceived.toStringAsFixed(0)} FCFA'),
                      const Spacer(),
                      Text(
                        _formatTime(delivery.deliveryTime),
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )).toList(),
                
                if (client.deliveries.length > 3) ...[
                  const SizedBox(height: 8),
                  Text(
                    '... et ${client.deliveries.length - 3} autres livraisons',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                
                const SizedBox(height: 16),
                
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // Appeler le client
                          _showCallDialog(client);
                        },
                        icon: const Icon(Icons.phone),
                        label: const Text('Appeler'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // Voir l'historique complet
                          _showClientHistory(client);
                        },
                        icon: const Icon(Icons.history),
                        label: const Text('Historique'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClientStat(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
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
            Icons.people_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _searchController.text.isEmpty
                ? 'Aucun client aujourd\'hui'
                : 'Aucun client trouvé',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchController.text.isEmpty
                ? 'Les clients apparaîtront après vos premières livraisons'
                : 'Essayez avec d\'autres mots-clés',
            style: TextStyle(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showCallDialog(ClientInfo client) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Appeler le client'),
        content: Text('Voulez-vous appeler ${client.name} au ${client.phone} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Ici, vous pourriez intégrer un plugin pour passer l'appel
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Appel vers ${client.phone}'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Appeler'),
          ),
        ],
      ),
    );
  }

  void _showClientHistory(ClientInfo client) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Historique - ${client.name}'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: client.deliveries.length,
            itemBuilder: (context, index) {
              final delivery = client.deliveries[index];
              return ListTile(
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.green,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
                title: Text('${delivery.totalQuantity}L - ${delivery.amountReceived.toStringAsFixed(0)} FCFA'),
                subtitle: Text(_formatDateTime(delivery.deliveryTime)),
                trailing: const Icon(Icons.check_circle, color: Colors.green, size: 16),
              );
            },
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

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month} à ${_formatTime(dateTime)}';
  }
}

class ClientInfo {
  final String name;
  final String phone;
  final String address;
  final List<Delivery> deliveries;

  ClientInfo({
    required this.name,
    required this.phone,
    required this.address,
    required this.deliveries,
  });

  factory ClientInfo.fromDelivery(Delivery delivery) {
    return ClientInfo(
      name: delivery.clientName,
      phone: delivery.clientPhone,
      address: delivery.clientAddress,
      deliveries: [delivery],
    );
  }

  void addDelivery(Delivery delivery) {
    deliveries.add(delivery);
  }

  int get deliveryCount => deliveries.length;
  
  int get totalQuantity => deliveries.fold(0, (sum, delivery) => sum + delivery.totalQuantity);
  
  double get totalAmount => deliveries.fold(0.0, (sum, delivery) => sum + delivery.amountReceived);
}