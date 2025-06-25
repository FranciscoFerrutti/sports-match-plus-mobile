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