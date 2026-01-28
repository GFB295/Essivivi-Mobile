class Delivery {
  final String? id;
  final String agentId;
  final String? tourId;
  final String clientId;
  final String clientName;
  final String clientPhone;
  final String clientAddress; // Changed from deliveryAddress
  final double latitude;
  final double longitude;
  final Map<String, int> quantities; // {"vitale": 10, "voltic": 5, "autres": 2}
  final int totalQuantity; // Added for compatibility
  final double pricePerLiter; // Added for compatibility
  final double amountReceived;
  final String? depositPhoto;
  final String? clientSignature;
  final DateTime deliveryTime;
  final String status;
  final bool isSynced;
  final String? notes;

  Delivery({
    this.id,
    required this.agentId,
    this.tourId,
    required this.clientId,
    required this.clientName,
    required this.clientPhone,
    required this.clientAddress, // Changed from deliveryAddress
    required this.latitude,
    required this.longitude,
    Map<String, int>? quantities,
    int? totalQuantity,
    this.pricePerLiter = 500.0, // Default price
    required this.amountReceived,
    this.depositPhoto,
    this.clientSignature,
    required this.deliveryTime,
    this.status = 'completed',
    this.isSynced = false,
    this.notes,
  }) : quantities = quantities ?? {},
       totalQuantity = totalQuantity ?? (quantities?.values.fold<int>(0, (sum, qty) => sum + qty) ?? 0);

  // Getter for backward compatibility
  String get deliveryAddress => clientAddress;

  factory Delivery.fromJson(Map<String, dynamic> json) {
    return Delivery(
      id: json['id'],
      agentId: json['agent_id'],
      tourId: json['tour_id'],
      clientId: json['client_id'],
      clientName: json['client_name'],
      clientPhone: json['client_phone'],
      clientAddress: json['client_address'] ?? json['delivery_address'], // Support both field names
      latitude: json['latitude']?.toDouble() ?? 0.0,
      longitude: json['longitude']?.toDouble() ?? 0.0,
      quantities: json['quantities'] != null ? Map<String, int>.from(json['quantities']) : {},
      totalQuantity: json['total_quantity']?.toInt(),
      pricePerLiter: json['price_per_liter']?.toDouble() ?? 500.0,
      amountReceived: json['amount_received']?.toDouble() ?? 0.0,
      depositPhoto: json['deposit_photo'],
      clientSignature: json['client_signature'],
      deliveryTime: json['delivery_time'] != null ? DateTime.parse(json['delivery_time']) : DateTime.now(),
      status: json['status'] ?? 'completed',
      isSynced: json['is_synced'] ?? false,
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'agent_id': agentId,
      'tour_id': tourId,
      'client_id': clientId,
      'client_name': clientName,
      'client_phone': clientPhone,
      'client_address': clientAddress,
      'delivery_address': clientAddress, // For backward compatibility
      'latitude': latitude,
      'longitude': longitude,
      'quantities': quantities,
      'total_quantity': totalQuantity,
      'price_per_liter': pricePerLiter,
      'amount_received': amountReceived,
      'deposit_photo': depositPhoto,
      'client_signature': clientSignature,
      'delivery_time': deliveryTime.toIso8601String(),
      'status': status,
      'is_synced': isSynced,
      'notes': notes,
    };
  }

  Delivery copyWith({
    String? id,
    String? agentId,
    String? tourId,
    String? clientId,
    String? clientName,
    String? clientPhone,
    String? clientAddress,
    double? latitude,
    double? longitude,
    Map<String, int>? quantities,
    int? totalQuantity,
    double? pricePerLiter,
    double? amountReceived,
    String? depositPhoto,
    String? clientSignature,
    DateTime? deliveryTime,
    String? status,
    bool? isSynced,
    String? notes,
  }) {
    return Delivery(
      id: id ?? this.id,
      agentId: agentId ?? this.agentId,
      tourId: tourId ?? this.tourId,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      clientAddress: clientAddress ?? this.clientAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      quantities: quantities ?? this.quantities,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      pricePerLiter: pricePerLiter ?? this.pricePerLiter,
      amountReceived: amountReceived ?? this.amountReceived,
      depositPhoto: depositPhoto ?? this.depositPhoto,
      clientSignature: clientSignature ?? this.clientSignature,
      deliveryTime: deliveryTime ?? this.deliveryTime,
      status: status ?? this.status,
      isSynced: isSynced ?? this.isSynced,
      notes: notes ?? this.notes,
    );
  }
}