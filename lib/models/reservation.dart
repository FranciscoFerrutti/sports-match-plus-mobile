
import 'package:sportsmatch_plus/constants/reservation_status.dart';

class Reservation {
  final String id;
  final String eventId;
  final String fieldId;
  final ReservationStatus status;

  Reservation({
    required this.id,
    required this.eventId,
    required this.fieldId,
    required this.status,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'],
      eventId: json['eventId'],
      fieldId: json['fieldId'],
      status: ReservationStatus.fromString(json['status']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventId': eventId,
      'fieldId': fieldId,
      'status': status.value,
    };
  }
}
