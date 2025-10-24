enum ParticipantStatus { pending, accepted }

class Participant {
  final int id;
  final int userId;
  final bool status; // Backend stores as BOOLEAN, true = accepted?
  final int eventId;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Optional extra info if API expands participant details
  final String? firstname;
  final String? lastname;
  final String? email;
  final String? phoneNumber;
  final String? imageUrl;
  final double? rating;
  final int? count;
  final bool? isRated;

  Participant({
    required this.id,
    required this.userId,
    required this.status,
    required this.eventId,
    required this.createdAt,
    required this.updatedAt,
    this.firstname,
    this.lastname,
    this.email,
    this.phoneNumber,
    this.imageUrl,
    this.rating,
    this.count,
    this.isRated,
  });

  factory Participant.fromJson(Map<String, dynamic> json) {
    return Participant(
      id: json['id'] as int,
      userId: json['userId'] as int,
      status: json['status'] as bool,
      eventId: json['eventId'] as int,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      firstname: json['firstname'],
      lastname: json['lastname'],
      email: json['email'],
      phoneNumber: json['phone_number'],
      imageUrl: json['image_url'],
      rating: (json['rating'] != null)
          ? double.tryParse(json['rating'].toString())
          : null,
      count: json['count'] as int?,
      isRated: json['is_rated'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'status': status,
      'eventId': eventId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'firstname': firstname,
      'lastname': lastname,
      'email': email,
      'phone_number': phoneNumber,
      'image_url': imageUrl,
      'rating': rating,
      'count': count,
      'is_rated': isRated,
    };
  }
}
