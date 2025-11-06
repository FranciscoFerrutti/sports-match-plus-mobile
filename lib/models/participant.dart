/// Local participant status representation (not always used by backend).
enum ParticipantStatus { pending, accepted }

/// Event participant with optional denormalized user info and rating.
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

  /// Creates a [Participant] instance.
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

  /// Creates a [Participant] from JSON, tolerating different field names and types.
  factory Participant.fromJson(Map<String, dynamic> json) {
    // Handle both 'status' and 'participantStatus' from API
    // participantStatus is the field name in the API response
    final bool participantStatus = json['participantStatus'] ?? json['status'] ?? false;
    
    // Handle optional fields that might not be present
    final int? participantId = json['id'] as int?;
    final int? eventIdValue = json['eventId'] as int?;
    final String? createdDate = json['created_at'] as String?;
    final String? updatedDate = json['updated_at'] as String?;
    
    // Handle rating object structure: { "rate": 0, "count": 0 }
    double? ratingValue;
    if (json['rating'] != null) {
      if (json['rating'] is Map) {
        ratingValue = (json['rating'] as Map)['rate'] != null
            ? double.tryParse(json['rating']['rate'].toString())
            : null;
      } else {
        ratingValue = double.tryParse(json['rating'].toString());
      }
    }
    
    // Handle userId as both int and string
    final dynamic userIdValue = json['userId'];
    final int userIdInt = userIdValue is int 
        ? userIdValue 
        : (userIdValue is String ? int.tryParse(userIdValue) ?? 0 : 0);
    
    return Participant(
      id: participantId ?? 0,
      userId: userIdInt,
      status: participantStatus,
      eventId: eventIdValue ?? 0,
      createdAt: createdDate != null ? DateTime.parse(createdDate) : DateTime.now(),
      updatedAt: updatedDate != null ? DateTime.parse(updatedDate) : DateTime.now(),
      firstname: json['firstname'],
      lastname: json['lastname'],
      email: json['email'],
      phoneNumber: json['phoneNumber'] ?? json['phone_number'],
      imageUrl: json['imageUrl'] ?? json['image_url'],
      rating: ratingValue,
      count: json['count'] as int?,
      isRated: json['isRated'] ?? json['is_rated'] as bool?,
    );
  }

  /// Serializes this participant to a JSON map compatible with the backend.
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
