class CourtAvailability {
  final int id;
  final int fieldId;
  final String? reservationId; // 🔧 Hacer nullable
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
    return CourtAvailability(
      id: json['id'] as int,
      fieldId: json['field_id'] as int,
      reservationId: json['reservationId'] as String?, // 🔧 Nullable cast
      availabilityDate: json['availability_date'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      slotStatus: json['slotStatus'] as String,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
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