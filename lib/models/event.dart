import 'package:intl/intl.dart';

class Event {
  final String id;
  final String sport;
  final String level;
  final String location;
  final String date;
  final String time;
  final int missingPlayers;
  final int duration;
  final String comments;
  final String creatorName;
  final bool hasCourt;
  final String? courtName;
  final String? courtPrice;
  final DateTime createdAt;

  Event({
    required this.id,
    required this.sport,
    required this.level,
    required this.location,
    required this.date,
    required this.time,
    required this.missingPlayers,
    required this.duration,
    required this.comments,
    required this.creatorName,
    this.hasCourt = false,
    this.courtName,
    this.courtPrice,
    required this.createdAt,
  });

  static Event fromJson(Map<String, dynamic> json) {
    final schedule = json['schedule'] as String;
    final dateTime = DateTime.parse(schedule);
    final formattedDate = DateFormat('dd/MM/yyyy').format(dateTime);
    final formattedTime = DateFormat('HH:mm').format(dateTime);

    return Event(
      id: json['id'] as String,
      sport: (json['sportId'] ?? '').toString(),
      level: (json['expertise'] ?? '').toString(),
      location: json['location'] as String,
      date: formattedDate,
      time: formattedTime,
      missingPlayers: int.tryParse(json['remaining'].toString()) ?? 0,
      duration: json['duration'] as int,
      comments: json['description'] as String,
      creatorName: json['owner']?['firstName'] ?? '',
      hasCourt: false, // TODO: create court logic
      courtName: null,
      courtPrice: null,
      createdAt: dateTime,
    );
  }

  Map<String, dynamic> toJson() {
    final formattedDate = DateFormat('yyyy-MM-dd').format(DateFormat('dd/MM/yyyy').parse(date));
    return {
      'sportId': sport,
      'expertise': int.tryParse(level) ?? 1,
      'location': location,
      'schedule': '$formattedDate $time',
      'description': comments,
      'remaining': missingPlayers,
      'duration': duration,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sport': sport,
      'level': level,
      'location': location,
      'date': date,
      'time': time,
      'missingPlayers': missingPlayers,
      'duration': duration,
      'comments': comments,
      'creatorName': creatorName,
      'hasCourt': hasCourt,
      'courtName': courtName,
      'courtPrice': courtPrice,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}