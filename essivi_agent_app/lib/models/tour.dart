import 'delivery.dart';

class Tour {
  final String? id;
  final String agentId;
  final DateTime startTime;
  final DateTime? endTime;
  final List<Delivery> deliveries;
  final String status; // active, completed, paused
  final double? startLatitude;
  final double? startLongitude;
  final double? endLatitude;
  final double? endLongitude;

  Tour({
    this.id,
    required this.agentId,
    required this.startTime,
    this.endTime,
    this.deliveries = const [],
    this.status = 'active',
    this.startLatitude,
    this.startLongitude,
    this.endLatitude,
    this.endLongitude,
  });

  Duration? get duration {
    if (endTime != null) {
      return endTime!.difference(startTime);
    }
    return DateTime.now().difference(startTime);
  }

  int get totalDeliveries => deliveries.length;

  int get totalQuantity => deliveries.fold(0, (sum, delivery) => sum + delivery.totalQuantity);

  double get totalAmount => deliveries.fold(0.0, (sum, delivery) => sum + delivery.amountReceived);

  bool get isActive => status == 'active';

  factory Tour.fromJson(Map<String, dynamic> json) {
    return Tour(
      id: json['id'],
      agentId: json['agent_id'],
      startTime: DateTime.parse(json['start_time']),
      endTime: json['end_time'] != null ? DateTime.parse(json['end_time']) : null,
      deliveries: (json['deliveries'] as List?)
          ?.map((d) => Delivery.fromJson(d))
          .toList() ?? [],
      status: json['status'] ?? 'active',
      startLatitude: json['start_latitude']?.toDouble(),
      startLongitude: json['start_longitude']?.toDouble(),
      endLatitude: json['end_latitude']?.toDouble(),
      endLongitude: json['end_longitude']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'agent_id': agentId,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'deliveries': deliveries.map((d) => d.toJson()).toList(),
      'status': status,
      'start_latitude': startLatitude,
      'start_longitude': startLongitude,
      'end_latitude': endLatitude,
      'end_longitude': endLongitude,
    };
  }

  Tour copyWith({
    String? id,
    String? agentId,
    DateTime? startTime,
    DateTime? endTime,
    List<Delivery>? deliveries,
    String? status,
    double? startLatitude,
    double? startLongitude,
    double? endLatitude,
    double? endLongitude,
  }) {
    return Tour(
      id: id ?? this.id,
      agentId: agentId ?? this.agentId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      deliveries: deliveries ?? this.deliveries,
      status: status ?? this.status,
      startLatitude: startLatitude ?? this.startLatitude,
      startLongitude: startLongitude ?? this.startLongitude,
      endLatitude: endLatitude ?? this.endLatitude,
      endLongitude: endLongitude ?? this.endLongitude,
    );
  }
}