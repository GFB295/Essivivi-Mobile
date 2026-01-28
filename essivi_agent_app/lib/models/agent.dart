class Agent {
  final String id;
  final String agentCode;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String? profilePhoto;
  final Tricycle? assignedTricycle;
  final bool isActive;
  final DateTime createdAt;

  Agent({
    required this.id,
    required this.agentCode,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    this.profilePhoto,
    this.assignedTricycle,
    required this.isActive,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName';

  factory Agent.fromJson(Map<String, dynamic> json) {
    return Agent(
      id: json['id'],
      agentCode: json['agent_code'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      phone: json['phone'],
      email: json['email'],
      profilePhoto: json['profile_photo'],
      assignedTricycle: json['tricycle'] != null 
          ? Tricycle.fromJson(json['tricycle']) 
          : null,
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'agent_code': agentCode,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'email': email,
      'profile_photo': profilePhoto,
      'tricycle': assignedTricycle?.toJson(),
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class Tricycle {
  final String id;
  final String registrationNumber;
  final String brand;
  final String model;
  final int year;
  final String color;
  final double maxCapacityKg;
  final double maxCapacityLiters;
  final String status;

  Tricycle({
    required this.id,
    required this.registrationNumber,
    required this.brand,
    required this.model,
    required this.year,
    required this.color,
    required this.maxCapacityKg,
    required this.maxCapacityLiters,
    required this.status,
  });

  factory Tricycle.fromJson(Map<String, dynamic> json) {
    return Tricycle(
      id: json['id'],
      registrationNumber: json['registration_number'],
      brand: json['brand'],
      model: json['model'],
      year: json['year'],
      color: json['color'],
      maxCapacityKg: json['max_capacity_kg'].toDouble(),
      maxCapacityLiters: json['max_capacity_liters'].toDouble(),
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'registration_number': registrationNumber,
      'brand': brand,
      'model': model,
      'year': year,
      'color': color,
      'max_capacity_kg': maxCapacityKg,
      'max_capacity_liters': maxCapacityLiters,
      'status': status,
    };
  }
}