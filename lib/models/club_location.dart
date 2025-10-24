class ClubLocation {
  final int id;
  final int clubId;
  final String geohash;
  final String address;
  final String locality;
  final double latitude;
  final double longitude;
  final DateTime createdAt;
  final DateTime updatedAt;

  ClubLocation({
    required this.id,
    required this.clubId,
    required this.geohash,
    required this.address,
    required this.locality,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ClubLocation.fromJson(Map<String, dynamic> json) {
    return ClubLocation(
      id: json['id'] as int,
      clubId: json['club_id'] as int,
      geohash: json['geohash'] as String,
      address: json['address'] as String,
      locality: json['locality'] as String,
      latitude: double.parse(json['latitude'].toString()),
      longitude: double.parse(json['longitude'].toString()),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'club_id': clubId,
      'geohash': geohash,
      'address': address,
      'locality': locality,
      'latitude': latitude,
      'longitude': longitude,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
