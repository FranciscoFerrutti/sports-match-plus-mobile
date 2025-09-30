import 'package:intl/intl.dart';
import 'participant.dart';
import 'user.dart';
import 'club.dart';

enum OrganizerType { USER, CLUB }

class Event {
  final int id;
  final int ownerId;
  final String description;
  final int sportId;
  final int duration;
  final DateTime schedule;
  final String location;
  final int expertise;
  final int remaining;
  final OrganizerType organizerType;
  final int status;

  final List<Participant> participants;

  final User? userOwner;
  final Club? clubOwner;

  final DateTime createdAt;
  final DateTime updatedAt;

  Event({
    required this.id,
    required this.ownerId,
    required this.description,
    required this.sportId,
    required this.duration,
    required this.schedule,
    required this.location,
    required this.expertise,
    required this.remaining,
    required this.organizerType,
    required this.status,
    this.participants = const [],
    this.userOwner,
    this.clubOwner,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Derived values for UI (formatted date/time)
  String get formattedDate => DateFormat('dd/MM/yyyy').format(schedule);
  String get formattedTime => DateFormat('HH:mm').format(schedule);

  /// JSON deserialization
  static Event fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'] as int,
      ownerId: json['ownerId'] as int,
      description: json['description'] as String? ?? '',
      sportId: json['sportId'] as int,
      duration: json['duration'] as int,
      schedule: DateTime.parse(json['schedule']),
      location: json['location'] as String,
      expertise: json['expertise'] as int,
      remaining: json['remaining'] is String
          ? int.tryParse(json['remaining']) ?? 0
          : json['remaining'] as int,
      organizerType: (json['organizerType'] as String).toUpperCase() == 'CLUB'
          ? OrganizerType.CLUB
          : OrganizerType.USER,
      status: json['status'] as int,
      participants: (json['participants'] as List<dynamic>? ?? [])
          .map((p) => Participant.fromJson(p))
          .toList(),
      userOwner: json['userOwner'] != null ? User.fromJson(json['userOwner']) : null,
      clubOwner: json['clubOwner'] != null ? Club.fromJson(json['clubOwner']) : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  /// JSON serialization (for API requests)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'description': description,
      'sportId': sportId,
      'duration': duration,
      'schedule': schedule.toIso8601String(),
      'location': location,
      'expertise': expertise,
      'remaining': remaining,
      'organizerType': organizerType.name,
      'status': status,
      'participants': participants.map((p) => p.toJson()).toList(),
      'userOwner': userOwner?.toJson(),
      'clubOwner': clubOwner?.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
