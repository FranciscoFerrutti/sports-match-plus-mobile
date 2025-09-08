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
    return Field(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      costPerSlot: double.parse(json['cost_per_slot'].toString()),
      capacity: json['capacity'] as int,
      clubId: json['club_id'] as int,
      club: json['club'] != null ? Club.fromJson(json['club']) : null,
      sports: json['sports'] != null
          ? (json['sports'] as List<dynamic>)
          .map((s) => Sport.fromJson(s))
          .toList()
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      slotDuration: json['slot_duration'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'cost_per_slot': costPerSlot,
      'capacity': capacity,
      'club_id': clubId,
      'club': club?.toJson(),
      'sports': sports?.map((s) => s.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'slot_duration': slotDuration,
    };
  }
}
