import 'dart:ffi';

class User {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String country;
  final String birthDate;
  /*
"rating": {
  "rate": 0,
	"count": 0
}
now comes the rating. Make it a Map with rate and count
   */
  final Map<String, dynamic> rating; // Changed to Map for rate and count
  final int matchesPlayed;
  final List<String> sports;
  final List<String> locations;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    required this.country,
    required this.birthDate,
    this.rating = const {'rate': 0.0, 'count': 0},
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
      firstName: 'Ignacio',
      lastName: 'Bruzone',
      email: 'mimimi@mail.com',
      phoneNumber: '+54 11 12341234',
      country: 'Argentina',
      birthDate: '12/12/2002',
      rating: {'rate': 0.0, 'count': 0},
      matchesPlayed: 0,
      sports: [],
      locations: [],
      createdAt: now,
      updatedAt: now,
    );
  }


  User copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    String? country,
    String? birthDate,
    Map<String, dynamic>? rating,
    int? matchesPlayed,
    List<String>? sports,
    List<String>? locations,
    String? profileImageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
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
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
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
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      country: map['country'] ?? '',
      birthDate: map['birthDate'] ?? '',
      rating: map['rating'] != null
          ? Map<String, dynamic>.from(map['rating'])
          : {'rate': 0.0, 'count': 0},
      matchesPlayed: map['matchesPlayed'] ?? 0,
      sports: List<String>.from(map['sports'] ?? []),
      locations: List<String>.from(map['locations'] ?? []),
      profileImageUrl: map['profileImageUrl'],
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(map['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  bool get isComplete {
    return firstName.isNotEmpty &&
        lastName.isNotEmpty &&
        email.isNotEmpty &&
        phoneNumber.isNotEmpty &&
        birthDate.isNotEmpty;
  }

  double get ratingValue { // TODO: Check
    if (rating.isEmpty || rating['rate'] == null) return 0.0;
    return (rating['rate'] as num).toDouble();
  }

  String get experienceLevel {
    if (matchesPlayed == 0) return 'Nuevo';
    if (matchesPlayed < 5) return 'Principiante';
    if (matchesPlayed < 20) return 'Intermedio';
    if (matchesPlayed < 50) return 'Avanzado';
    return 'Experto';
  }


  String get initials {
    final first = firstName.trim() ?? '';
    final last = lastName.trim() ?? '';

    if (first.isNotEmpty && last.isNotEmpty) {
      return '${first[0].toUpperCase()}${last[0].toUpperCase()}';
    }

    if (first.isNotEmpty) {
      return first.length >= 2
          ? first.substring(0, 2).toUpperCase()
          : first.toUpperCase();
    }

    if (last.isNotEmpty) {
      return last.length >= 2
          ? last.substring(0, 2).toUpperCase()
          : last.toUpperCase();
    }

    return 'UN';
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
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      country: json['country'] ?? '',
      birthDate: json['birthDate'] ?? '',
      rating: (json['rating'] != null && json['rating'] is Map)
          ? Map<String, dynamic>.from(json['rating'])
          : {'rate': 0.0, 'count': 0},
      matchesPlayed: json['matchesPlayed'] ?? 0,
      sports: List<String>.from(json['sports'] ?? []),
      locations: List<String>.from(json['locations'] ?? []),
      profileImageUrl: json['profileImageUrl'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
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

  @override
  String toString() {
    return 'User(id: $id, name: $firstName, email: $email, rating: $rating, matchesPlayed: $matchesPlayed)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}