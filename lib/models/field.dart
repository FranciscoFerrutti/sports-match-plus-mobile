import 'club.dart';
import 'sport.dart';

/// Sports field/court model with optional sports relation and metadata.
class Field {
  final int id;
  final String name;
  final String? description;
  final double cost;
  final int capacity;
  final int clubId;
  final List<Sport>? sports; // relación muchos a muchos
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int slotDuration;

  /// Returns [sports] as an unmodifiable list, or empty list when null.
  List<Sport> get sportsOrEmpty => sports != null ? List.unmodifiable(sports!) : const [];

  /// Creates a [Field] instance.
  Field({
    required this.id,
    required this.name,
    this.description,
    required this.cost,
    required this.capacity,
    required this.clubId,
    this.sports,
    required this.createdAt,
    required this.updatedAt,
    required this.slotDuration,
  });

  /// Creates a [Field] from JSON, validating required fields and parsing types.
  factory Field.fromJson(Map<String, dynamic> json) {
    try {
      // Validar campos obligatorios
      if (json['id'] == null || json['name'] == null || json['cost'] == null ||
          json['capacity'] == null || json['club_id'] == null ||
          json['slot_duration'] == null) {
        throw const FormatException("Faltan campos obligatorios en Field.fromJson");
      }

      return Field(
        id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
        name: json['name'] as String,
        description: json['description'] as String?,
        cost: double.tryParse(json['cost'].toString()) ??
            (throw const FormatException("El campo cost no es numérico válido")),
        capacity: json['capacity'] is int ? json['capacity'] : int.parse(json['capacity'].toString()),
        clubId: json['club_id'] is int ? json['club_id'] : int.parse(json['club_id'].toString()),
        sports: json['sports'] != null
            ? (json['sports'] as List<dynamic>)
            .map((s) => Sport.fromJson(s as Map<String, dynamic>))
            .toList()
            : [],
        createdAt: DateTime.tryParse(json['created_at'].toString()),
        updatedAt: DateTime.tryParse(json['updated_at'].toString()),
        slotDuration: json['slot_duration'] is int
            ? json['slot_duration']
            : int.parse(json['slot_duration'].toString()),
      );
    } catch (e) {
      throw FormatException("Error parseando Field: $e, data: $json");
    }
  }

  /// Serializes this field to a JSON map.
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'id': id,
      'name': name,
      'cost': cost,
      'capacity': capacity,
      'club_id': clubId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'slot_duration': slotDuration,
    };

    if (description != null) {
      data['description'] = description;
    }
    if (sports != null && sports!.isNotEmpty) {
      data['sports'] = sports!.map((s) => s.toJson()).toList();
    }

    return data;
  }

  /// Returns a new [Field] with selected fields replaced.
  Field copyWith({
    int? id,
    String? name,
    String? description,
    double? cost,
    int? capacity,
    int? clubId,
    Club? club,
    List<Sport>? sports,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? slotDuration,
  }) {
    return Field(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      cost: cost ?? this.cost,
      capacity: capacity ?? this.capacity,
      clubId: clubId ?? this.clubId,
      sports: sports ?? this.sports,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      slotDuration: slotDuration ?? this.slotDuration,
    );
  }


}
