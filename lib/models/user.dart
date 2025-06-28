class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String country;
  final String birthDate;
  final double rating;
  final int matchesPlayed;
  final List<String> sports;
  final List<String> locations;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.country,
    required this.birthDate,
    this.rating = 0.0,
    this.matchesPlayed = 0,
    this.sports = const [],
    this.locations = const [],
    this.profileImageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  // Constructor para crear un usuario por defecto
  factory User.defaultUser() {
    final now = DateTime.now();
    return User(
      id: 'default_user',
      name: 'Fran Ferr',
      email: 'fran@example.com',
      phone: '+54 11 40931411',
      country: 'Argentina',
      birthDate: '22/07/2002',
      rating: 0.0,
      matchesPlayed: 0,
      sports: [],
      locations: [],
      createdAt: now,
      updatedAt: now,
    );
  }


  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? country,
    String? birthDate,
    double? rating,
    int? matchesPlayed,
    List<String>? sports,
    List<String>? locations,
    String? profileImageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      country: country ?? this.country,
      birthDate: birthDate ?? this.birthDate,
      rating: rating ?? this.rating,
      matchesPlayed: matchesPlayed ?? this.matchesPlayed,
      sports: sports ?? List.from(this.sports),
      locations: locations ?? List.from(this.locations),
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Convertir a Map para almacenamiento
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'country': country,
      'birthDate': birthDate,
      'rating': rating,
      'matchesPlayed': matchesPlayed,
      'sports': sports,
      'locations': locations,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Crear desde Map
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      country: map['country'] ?? '',
      birthDate: map['birthDate'] ?? '',
      rating: (map['rating'] ?? 0.0).toDouble(),
      matchesPlayed: map['matchesPlayed'] ?? 0,
      sports: List<String>.from(map['sports'] ?? []),
      locations: List<String>.from(map['locations'] ?? []),
      profileImageUrl: map['profileImageUrl'],
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(map['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  bool get isComplete {
    return name.isNotEmpty &&
        email.isNotEmpty &&
        phone.isNotEmpty &&
        country.isNotEmpty &&
        birthDate.isNotEmpty;
  }


  String get experienceLevel {
    if (matchesPlayed == 0) return 'Nuevo';
    if (matchesPlayed < 5) return 'Principiante';
    if (matchesPlayed < 20) return 'Intermedio';
    if (matchesPlayed < 50) return 'Avanzado';
    return 'Experto';
  }


  String get initials {
    if (name.isEmpty) return 'U';
    final names = name.split(' ');
    if (names.length == 1) {
      return names[0].substring(0, 1).toUpperCase();
    }
    return '${names[0].substring(0, 1)}${names[1].substring(0, 1)}'.toUpperCase();
  }


  String get firstName {
    if (name.isEmpty) return '';
    return name.split(' ').first;
  }


  bool hasSport(String sport) {
    return sports.contains(sport);
  }


  bool hasLocation(String location) {
    return locations.contains(location);
  }

  static User fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      country: json['country'] ?? '',
      birthDate: json['birthDate'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      matchesPlayed: json['matchesPlayed'] ?? 0,
      sports: List<String>.from(json['sports'] ?? []),
      locations: List<String>.from(json['locations'] ?? []),
      profileImageUrl: json['profileImageUrl'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  @override
  String toString() {
    return 'User(id: $id, name: $name, email: $email, rating: $rating, matchesPlayed: $matchesPlayed)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}