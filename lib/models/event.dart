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
    return Event(
      id: json['id'] as String,
      sport: json['sport'] as String,
      level: json['level'] as String,
      location: json['location'] as String,
      date: json['date'] as String,
      time: json['time'] as String,
      missingPlayers: json['missingPlayers'] as int,
      duration: json['duration'] as int,
      comments: json['comments'] as String,
      creatorName: json['creatorName'] as String,
      hasCourt: json['hasCourt'] as bool? ?? false,
      courtName: json['courtName'] as String?,
      courtPrice: json['courtPrice'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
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