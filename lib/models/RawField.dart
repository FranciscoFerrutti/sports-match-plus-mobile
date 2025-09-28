// lib/models/raw_field.dart
class RawField {
  final int id;
  final String name;
  final String description;
  final int costPerSlot;
  final int capacity;
  final int slotDuration;
  final int clubId;
  final List<RawSport> sports;
  final RawClub club;

  RawField({
    required this.id,
    required this.name,
    required this.description,
    required this.costPerSlot,
    required this.capacity,
    required this.slotDuration,
    required this.clubId,
    required this.sports,
    required this.club,
  });

  factory RawField.fromJson(Map<String, dynamic> json) {
    print('RawField.fromJson input: $json');

    return RawField(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      costPerSlot: json['cost'] as int, // Fix key name
      capacity: json['capacity'] ?? 0,
      slotDuration: json['slot_duration'] as int,
      clubId: json['club_id'] as int,
      sports: (json['sports'] as List<dynamic>)
          .map((e) => RawSport.fromJson(e as Map<String, dynamic>))
          .toList(),
      club: json.containsKey('club') && json['club'] != null
          ? RawClub.fromJson(json['club'] as Map<String, dynamic>)
          : RawClub(
        id: 0,
        name: '',
        email: '',
        phoneNumber: '',
        description: '',
        imageUrl: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        location: RawLocation(locality: json['location'] ?? ''),
      ),
    );
  }

}

class RawSport {
  final int id;
  final String name;

  RawSport({required this.id, required this.name});

  factory RawSport.fromJson(Map<String, dynamic> json) {
    return RawSport(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }
}

class RawClub {
  final int id;
  final String name;
  final String email;
  final String phoneNumber;
  final String description;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final RawLocation location;

  RawClub({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.description,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
    required this.location,
  });

  factory RawClub.fromJson(Map<String, dynamic> json) {
    return RawClub(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      phoneNumber: json['phone_number'] as String,
      description: json['description'] as String,
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      location: RawLocation.fromJson(json['location'] as Map<String, dynamic>),
    );
  }
}

class RawLocation {
  final String locality;

  RawLocation({required this.locality});

  factory RawLocation.fromJson(Map<String, dynamic> json) {
    return RawLocation(
      locality: json['locality'] as String,
    );
  }
}
