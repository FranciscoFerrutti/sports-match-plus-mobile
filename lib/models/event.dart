import 'package:intl/intl.dart';
import 'participant.dart';
import 'user.dart';
import 'club.dart';

/// Organizer type for an event: either a user or a club.
enum OrganizerType { USER, CLUB }

/// Event model representing a sports match announcement with schedule,
/// capacity, ownership, and participant list.
class Event {
  final int id;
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

  final DateTime? createdAt;
  final DateTime? updatedAt;

  Event({
    required this.id,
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
    this.createdAt,
    this.updatedAt,
  });

  /// Derived values for UI (formatted date/time)
  String get formattedDate => DateFormat('dd/MM/yyyy').format(schedule);
  String get formattedTime => DateFormat('HH:mm').format(schedule);

  ///  Helper to safely parse int from dynamic (handles both int and String)
  static int _parseInt(dynamic value, {int defaultValue = 0}) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  /// JSON deserialization with safe type handling.
  static Event fromJson(Map<String, dynamic> json) {
    return Event(
      id: _parseInt(json['id']),
      description: json['description'] as String? ?? '',
      sportId: _parseInt(json['sportId']),
      duration: _parseInt(json['duration']),
      schedule: DateTime.parse(json['schedule']),
      location: json['location'] as String,
      expertise: _parseInt(json['expertise']),
      remaining: _parseInt(json['remaining']),
      organizerType: (json['organizerType'] as String).toUpperCase() == 'CLUB'
          ? OrganizerType.CLUB
          : OrganizerType.USER,
      status: _parseInt(json['status']),
      participants: (json['participants'] as List<dynamic>? ?? [])
          .map((p) => Participant.fromJson(p))
          .toList(),
      userOwner: (json['organizerType'] as String).toUpperCase() == 'USER' ? User.fromJson(json['owner']) : null,
      clubOwner: (json['organizerType'] as String).toUpperCase() == 'CLUB' ? Club.fromJson(json['owner']) : null,
      createdAt: json['created_at'] !=null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] !=null? DateTime.parse(json['updated_at']) : null,
    );
  }

  /// JSON serialization (for API requests)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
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
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'Event(id: $id,  description: $description, sportId: $sportId, duration: $duration, schedule: $schedule, location: $location, expertise: $expertise, remaining: $remaining, organizerType: $organizerType, status: $status, participants: $participants, userOwner: $userOwner, clubOwner: $clubOwner, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

