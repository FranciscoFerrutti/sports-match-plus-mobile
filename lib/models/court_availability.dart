class CourtAvailability {
  final int id;
  final int fieldId;
  final String? reservationId; // nullable
  final String availabilityDate;
  final String startTime;
  final String endTime;
  final String slotStatus;
  final String createdAt;
  final String updatedAt;

  CourtAvailability({
    required this.id,
    required this.fieldId,
    this.reservationId, // 🔧 Opcional
    required this.availabilityDate,
    required this.startTime,
    required this.endTime,
    required this.slotStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CourtAvailability.fromJson(Map<String, dynamic> json) {
    // tolerate snake_case and camelCase API responses
    final dynamic reservationDyn = json['reservation_id'] ?? json['reservationId'];
    final dynamic slotStatusDyn = json['slot_status'] ?? json['slotStatus'];
    return CourtAvailability(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      fieldId: json['field_id'] is int ? json['field_id'] as int : int.parse(json['field_id'].toString()),
      reservationId: reservationDyn?.toString(),
      availabilityDate: (json['availability_date'] ?? json['availabilityDate']).toString(),
      startTime: (json['start_time'] ?? json['startTime']).toString(),
      endTime: (json['end_time'] ?? json['endTime']).toString(),
      slotStatus: slotStatusDyn.toString(),
      createdAt: (json['created_at'] ?? json['createdAt']).toString(),
      updatedAt: (json['updated_at'] ?? json['updatedAt']).toString(),
    );
  }

  // 🔧 Helper para saber si está disponible
  bool get isAvailable => slotStatus.toLowerCase() == 'available';

  // 🔧 Helper para saber si está reservado
  bool get isReserved => reservationId != null;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'field_id': fieldId,
      'reservationId': reservationId,
      'availability_date': availabilityDate,
      'start_time': startTime,
      'end_time': endTime,
      'slotStatus': slotStatus,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}