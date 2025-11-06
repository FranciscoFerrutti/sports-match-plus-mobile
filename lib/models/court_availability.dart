/// Availability slot for a court/field on a given date.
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

  /// Creates a [CourtAvailability] instance.
  CourtAvailability({
    required this.id,
    required this.fieldId,
    this.reservationId, //  Opcional
    required this.availabilityDate,
    required this.startTime,
    required this.endTime,
    required this.slotStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a [CourtAvailability] from JSON (camelCase or snake_case).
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

  /// Returns true if the slot is marked as available.
  bool get isAvailable => slotStatus.toLowerCase() == 'available';

  /// Returns true if there is a reservation associated to the slot.
  bool get isReserved => reservationId != null;

  /// Serializes the availability to JSON.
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
