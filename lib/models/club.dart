import 'club_location.dart';
import 'field.dart';
import 'event.dart';

/// Sports club entity with optional embedded location, fields and events.
class Club {
  final int id;
  final String name;
  final String phoneNumber;
  final String email;
  final String? description;
  final String? imageUrl;
  final ClubLocation? location;
  final List<Field> fields;
  final List<Event> events;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Creates a [Club] instance.
  Club({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.email,
    this.description,
    this.imageUrl,
    this.location,
    this.fields = const [],
    this.events = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a [Club] from JSON. Accepts either a structured `location` or
  /// a plain `location` string with optional `address`.
  factory Club.fromJson(Map<String, dynamic> json) {
    // Handle location dynamically - can be either ClubLocation object or simple strings
    ClubLocation? location;
    if (json['location'] != null) {
      if (json['location'] is Map<String, dynamic>) {
        // It's a ClubLocation object
        location = ClubLocation.fromJson(json['location']);
      } else if (json['location'] is String) {
        // It's a simple string, create a mock ClubLocation
        location = ClubLocation(
          id: 0, // Mock ID
          clubId: json['id'] as int,
          geohash: '', // Empty geohash
          address: json['address'] as String? ?? '',
          locality: json['location'] as String,
          latitude: 0.0, // Mock coordinates
          longitude: 0.0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }
    }

    return Club(
      id: json['id'] as int,
      name: json['name'] as String,
      phoneNumber: json['phone_number'] as String,
      email: json['email'] as String,
      description: json['description'],
      imageUrl: json['image_url'],
      location: location,
      fields: (json['fields'] as List<dynamic>? ?? [])
          .map((f) => Field.fromJson(f))
          .toList(),
      events: (json['events'] as List<dynamic>? ?? [])
          .map((e) => Event.fromJson(e))
          .toList(),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  /// Serializes this club to a JSON map including nested relations.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone_number': phoneNumber,
      'email': email,
      'description': description,
      'image_url': imageUrl,
      'location': location?.toJson(),
      'fields': fields.map((f) => f.toJson()).toList(),
      'events': events.map((e) => e.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
