/// Simple sport model with id and name.
class Sport {
  final int id;
  final String name;

  /// Creates a [Sport] instance.
  Sport({
    required this.id,
    required this.name,
  });

  /// Creates a [Sport] from a JSON map.
  factory Sport.fromJson(Map<String, dynamic> json) {
    return Sport(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }

  /// Creates a [Sport] from a plain [Map].
  factory Sport.fromMap(Map<String, dynamic> map) {
    return Sport(
      id: map['id'] as int,
      name: map['name'] as String,
    );
  }

  /// Converts this sport to a plain [Map].
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  /// Serializes this sport to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }

  @override
  String toString() {
    return String.fromCharCodes(name.codeUnits);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other.runtimeType != runtimeType) return false;
    final Sport otherSport = other as Sport;
    return id == otherSport.id && name == otherSport.name;
  }

  @override
  int get hashCode {
    return id.hashCode ^ name.hashCode;
  }

}
