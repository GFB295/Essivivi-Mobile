class Client {
  final String? id;
  final String businessName;
  final String responsibleName;
  final String phone;
  final String? email;
  final String address;
  final double? latitude;
  final double? longitude;
  final String clientType; // detaillant, grossiste, institution
  final String? businessPhoto;
  final bool isActive;
  final DateTime createdAt;

  Client({
    this.id,
    required this.businessName,
    required this.responsibleName,
    required this.phone,
    this.email,
    required this.address,
    this.latitude,
    this.longitude,
    this.clientType = 'detaillant',
    this.businessPhoto,
    this.isActive = true,
    required this.createdAt,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      businessName: json['business_name'],
      responsibleName: json['responsible_name'],
      phone: json['phone'],
      email: json['email'],
      address: json['address'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      clientType: json['client_type'] ?? 'detaillant',
      businessPhoto: json['business_photo'],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'business_name': businessName,
      'responsible_name': responsibleName,
      'phone': phone,
      'email': email,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'client_type': clientType,
      'business_photo': businessPhoto,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Client copyWith({
    String? id,
    String? businessName,
    String? responsibleName,
    String? phone,
    String? email,
    String? address,
    double? latitude,
    double? longitude,
    String? clientType,
    String? businessPhoto,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Client(
      id: id ?? this.id,
      businessName: businessName ?? this.businessName,
      responsibleName: responsibleName ?? this.responsibleName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      clientType: clientType ?? this.clientType,
      businessPhoto: businessPhoto ?? this.businessPhoto,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}