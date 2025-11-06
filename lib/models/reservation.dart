
import 'package:sportsmatch_plus/constants/reservation_status.dart';
import 'package:sportsmatch_plus/models/payment_info.dart';

/// Reservation aggregate for an event and field, including slots and payment.
class Reservation {
  final String id;
  final String eventId;
  final String fieldId;
  final ReservationStatus status;
  final double? cost;
  final List<ReservedTimeSlot>? timeSlots;
  final ReservedField? field;
  final PaymentInfo? payment;

  /// Creates a [Reservation] instance.
  Reservation({
    required this.id,
    required this.eventId,
    required this.fieldId,
    required this.status,
    this.cost,
    this.timeSlots,
    this.field,
    this.payment,
  });

  /// Creates a [Reservation] from JSON. Tolerates simple type variations.
  factory Reservation.fromJson(Map<String, dynamic> json) {
    try {
      final id = json['id']?.toString();
      final eventId = json['eventId']?.toString();
      final fieldId = json['fieldId']?.toString();
      final status = ReservationStatus.fromString(json['status']);
      final cost = json['cost'] != null ? double.tryParse(json['cost'].toString()) : null;

      // Parse timeSlots with debug
      List<ReservedTimeSlot>? timeSlots;
      if (json['timeSlots'] != null) {
        try {
          timeSlots = (json['timeSlots'] as List).map((e) {
            return ReservedTimeSlot.fromJson(e);
          }).toList();
        } catch (e) {
          rethrow;
        }
      }
      
      // Parse field with debug
      ReservedField? field;
      if (json['field'] != null) {
        try {
          field = ReservedField.fromJson(json['field']);
        } catch (e) {
          rethrow;
        }
      }
      
      // Parse payment with debug
      PaymentInfo? payment;
      if (json['payment'] != null) {
        try {
          payment = PaymentInfo.fromJson(json['payment']);
        } catch (e) {
          rethrow;
        }
      }
      
      return Reservation(
        id: id!,
        eventId: eventId!,
        fieldId: fieldId!,
        status: status,
        cost: cost,
        timeSlots: timeSlots,
        field: field,
        payment: payment,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Serializes this reservation to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventId': eventId,
      'fieldId': fieldId,
      'status': status.value,
      if (cost != null) 'cost': cost,
      if (timeSlots != null) 'timeSlots': timeSlots!.map((e) => e.toJson()).toList(),
      if (field != null) 'field': field!.toJson(),
      if (payment != null) 'payment': payment!.toJson(),
    };
  }
}

/// Reserved time slot details for a reservation day.
class ReservedTimeSlot {
  final String id;
  final String startTime;
  final String endTime;
  final String date;

  /// Creates a [ReservedTimeSlot] instance.
  ReservedTimeSlot({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.date,
  });

  /// Creates a [ReservedTimeSlot] from JSON.
  factory ReservedTimeSlot.fromJson(Map<String, dynamic> json) {
    try {
      final id = json['id']?.toString();
      final startTime = json['startTime']?.toString();
      final endTime = json['endTime']?.toString();
      final date = json['date']?.toString();
      return ReservedTimeSlot(
        id: id!,
        startTime: startTime!,
        endTime: endTime!,
        date: date!,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Serializes the slot to JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'startTime': startTime,
      'endTime': endTime,
      'date': date,
    };
  }
}

/// Minimal field information embedded in a reservation payload.
class ReservedField {
  final String name;
  final String clubId;
  final String clubName;
  final String description;
  final String address;

  /// Creates a [ReservedField] instance.
  ReservedField({
    required this.name,
    required this.clubId,
    required this.clubName,
    required this.description,
    required this.address,
  });

  /// Creates a [ReservedField] from JSON.
  factory ReservedField.fromJson(Map<String, dynamic> json) {
    try {
      final name = json['name']?.toString();
      final clubId = json['clubId']?.toString();
      final clubName = json['clubName']?.toString();
      final description = json['description']?.toString();
      final address = json['address']?.toString();

      return ReservedField(
        name: name!,
        clubId: clubId!,
        clubName: clubName!,
        description: description!,
        address: address!,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Serializes embedded field info to JSON.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'clubId': clubId,
      'clubName': clubName,
      'description': description,
      'address': address,
    };
  }
}
