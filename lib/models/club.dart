import 'club_location.dart';
import 'field.dart';
import 'event.dart';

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

  factory Club.fromJson(Map<String, dynamic> json) {
    return Club(
      id: json['id'] as int,
      name: json['name'] as String,
      phoneNumber: json['phone_number'] as String,
      email: json['email'] as String,
      description: json['description'],
      imageUrl: json['image_url'],
      location: json['location'] != null
          ? ClubLocation.fromJson(json['location'])
          : null,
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
