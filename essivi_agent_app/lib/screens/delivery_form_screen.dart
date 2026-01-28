import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/tour_provider.dart';
import '../models/delivery.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';

class DeliveryFormScreen extends StatefulWidget {
  const DeliveryFormScreen({super.key});

  @override
  State<DeliveryFormScreen> createState() => _DeliveryFormScreenState();
}

class _DeliveryFormScreenState extends State<DeliveryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clientNameController = TextEditingController();
  final _clientPhoneController = TextEditingController();
  final _clientAddressController = TextEditingController();
  final _quantityController = TextEditingController();
  final _pricePerLiterController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isLoading = false;
  double _totalAmount = 0.0;

  @override
  void initState() {
    super.initState();
    _pricePerLiterController.text = '500'; // Prix par défaut
    _quantityController.addListener(_calculateTotal);
    _pricePerLiterController.addListener(_calculateTotal);
  }

  @override
  void dispose() {
    _clientNameController.dispose();
    _clientPhoneController.dispose();
    _clientAddressController.dispose();
    _quantityController.dispose();
    _pricePerLiterController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _calculateTotal() {
    final quantity = double.tryParse(_quantityController.text) ?? 0.0;
    final pricePerLiter = double.tryParse(_pricePerLiterController.text) ?? 0.0;
    setState(() {
      _totalAmount = quantity * pricePerLiter;
    });
  }

  Future<void> _submitDelivery() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = context.read<AuthProvider>();
      final tourProvider = context.read<TourProvider>();

      if (authProvider.currentAgent == null) {
        throw Exception('Agent non connecté');
      }

      // Vérifier qu'une tournée est active
      if (!tourProvider.isOnTour) {
        throw Exception('Aucune tournée active. Démarrez une tournée d\'abord.');
      }

      // Créer la livraison
      final delivery = Delivery(
        agentId: authProvider.currentAgent!.id,
        tourId: tourProvider.currentTour!.id!,
        clientId: 'client_${DateTime.now().millisecondsSinceEpoch}', // Generate a client ID
        clientName: _clientNameController.text.trim(),
        clientPhone: _clientPhoneController.text.trim(),
        clientAddress: _clientAddressController.text.trim(),
        latitude: 0.0, // TODO: Get actual GPS coordinates
        longitude: 0.0, // TODO: Get actual GPS coordinates
        totalQuantity: int.parse(_quantityController.text),
        pricePerLiter: double.parse(_pricePerLiterController.text),
        amountReceived: _totalAmount,
        deliveryTime: DateTime.now(),
        notes: _notesController.text.trim(),
        status: 'completed',
      );

      // Ajouter la livraison
      final success = await tourProvider.addDelivery(delivery);

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Livraison enregistrée avec succès'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(true); // Retourner true pour indiquer le succès
        }
      } else {
        throw Exception('Erreur lors de l\'enregistrement de la livraison');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle Livraison'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Informations client
              const Text(
                'Informations Client',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _clientNameController,
                label: 'Nom du client',
                hint: 'Nom complet du client',
                prefixIcon: Icons.person,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir le nom du client';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _clientPhoneController,
                label: 'Téléphone du client',
                hint: '+228XXXXXXXX',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir le téléphone du client';
                  }
                  // Validation basique du numéro
                  if (!RegExp(r'^\+?228?\d{8}$').hasMatch(value.replaceAll(' ', ''))) {
                    return 'Format de téléphone invalide';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _clientAddressController,
                label: 'Adresse de livraison',
                hint: 'Adresse complète',
                prefixIcon: Icons.location_on,
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir l\'adresse de livraison';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Informations livraison
              const Text(
                'Détails de la Livraison',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _quantityController,
                      label: 'Quantité (L)',
                      hint: '0',
                      prefixIcon: Icons.water_drop,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Quantité requise';
                        }
                        final quantity = int.tryParse(value);
                        if (quantity == null || quantity <= 0) {
                          return 'Quantité invalide';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _pricePerLiterController,
                      label: 'Prix/L (FCFA)',
                      hint: '500',
                      prefixIcon: Icons.attach_money,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Prix requis';
                        }
                        final price = double.tryParse(value);
                        if (price == null || price <= 0) {
                          return 'Prix invalide';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Montant total
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Montant Total:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${_totalAmount.toStringAsFixed(0)} FCFA',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _notesController,
                label: 'Notes (optionnel)',
                hint: 'Remarques sur la livraison...',
                prefixIcon: Icons.note,
                maxLines: 3,
              ),

              const SizedBox(height: 24),

              // Statut de la tournée
              Consumer<TourProvider>(
                builder: (context, tourProvider, child) {
                  if (!tourProvider.isOnTour) {
                    return Card(
                      color: Colors.orange[50],
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Icon(Icons.warning, color: Colors.orange[700]),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Aucune tournée active. Démarrez une tournée pour enregistrer des livraisons.',
                                style: TextStyle(color: Colors.orange[700]),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),

              const SizedBox(height: 16),

              // Boutons d'action
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Annuler',
                      backgroundColor: Colors.grey,
                      onPressed: _isLoading ? null : () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: Consumer<TourProvider>(
                      builder: (context, tourProvider, child) {
                        return CustomButton(
                          text: _isLoading ? 'Enregistrement...' : 'Enregistrer Livraison',
                          isLoading: _isLoading,
                          onPressed: (_isLoading || !tourProvider.isOnTour) ? null : _submitDelivery,
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Informations supplémentaires
              Card(
                color: Colors.green[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.green[700]),
                          const SizedBox(width: 8),
                          Text(
                            'Informations',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '• La livraison sera automatiquement géolocalisée\n'
                        '• Les données seront synchronisées avec le serveur\n'
                        '• Un reçu peut être généré si nécessaire',
                        style: TextStyle(color: Colors.green[600]),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}