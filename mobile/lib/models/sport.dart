
class Sport {
  final int id;
  final String name;

  Sport({
    required this.id,
    required this.name,
  });

  factory Sport.fromJson(Map<String, dynamic> json) {
    return Sport(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }

  factory Sport.fromMap(Map<String, dynamic> map) {
    return Sport(
      id: map['id'] as int,
      name: map['name'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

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
