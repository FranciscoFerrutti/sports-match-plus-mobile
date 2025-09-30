import 'club.dart';
import 'sport.dart';

class Field {
  final int id;
  final String name;
  final String? description;
  final double costPerSlot;
  final int capacity;
  final int clubId;
  final Club? club; // relación opcional
  final List<Sport>? sports; // relación muchos a muchos
  final DateTime createdAt;
  final DateTime updatedAt;
  final int slotDuration;

  List<Sport> get sportsOrEmpty => sports != null ? List.unmodifiable(sports!) : const [];

  Field({
    required this.id,
    required this.name,
    this.description,
    required this.costPerSlot,
    required this.capacity,
    required this.clubId,
    this.club,
    this.sports,
    required this.createdAt,
    required this.updatedAt,
    required this.slotDuration,
  });

  factory Field.fromJson(Map<String, dynamic> json) {
    try {
      // Validar campos obligatorios
      if (json['id'] == null || json['name'] == null || json['cost_per_slot'] == null ||
          json['capacity'] == null || json['club_id'] == null ||
          json['created_at'] == null || json['updated_at'] == null ||
          json['slot_duration'] == null) {
        throw const FormatException("Faltan campos obligatorios en Field.fromJson");
      }

      return Field(
        id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
        name: json['name'] as String,
        description: json['description'] as String?,
        costPerSlot: double.tryParse(json['cost_per_slot'].toString()) ??
            (throw const FormatException("El campo cost_per_slot no es numérico válido")),
        capacity: json['capacity'] is int ? json['capacity'] : int.parse(json['capacity'].toString()),
        clubId: json['club_id'] is int ? json['club_id'] : int.parse(json['club_id'].toString()),
        club: json['club'] != null
            ? Club.fromJson(json['club'] as Map<String, dynamic>)
            : null,
        sports: json['sports'] != null
            ? (json['sports'] as List<dynamic>)
            .map((s) => Sport.fromJson(s as Map<String, dynamic>))
            .toList()
            : [],
        createdAt: DateTime.tryParse(json['created_at'].toString()) ??
            (throw const FormatException("Fecha inválida en created_at")),
        updatedAt: DateTime.tryParse(json['updated_at'].toString()) ??
            (throw const FormatException("Fecha inválida en updated_at")),
        slotDuration: json['slot_duration'] is int
            ? json['slot_duration']
            : int.parse(json['slot_duration'].toString()),
      );
    } catch (e) {
      throw FormatException("Error parseando Field: $e, data: $json");
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'id': id,
      'name': name,
      'cost_per_slot': costPerSlot,
      'capacity': capacity,
      'club_id': clubId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'slot_duration': slotDuration,
    };

    if (description != null) {
      data['description'] = description;
    }
    if (club != null) {
      data['club'] = club!.toJson();
    }
    if (sports != null && sports!.isNotEmpty) {
      data['sports'] = sports!.map((s) => s.toJson()).toList();
    }

    return data;
  }

}
