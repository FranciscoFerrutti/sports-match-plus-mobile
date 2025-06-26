class ProfileService {
  static final ProfileService _instance = ProfileService._internal();
  factory ProfileService() => _instance;
  ProfileService._internal();

  // Datos del perfil (temporales, se resetean al reiniciar la app)
  String _name = 'Fran Ferr';
  String _phone = '+54 11 40931411';
  String _country = 'Argentina';
  String _birthDate = '22/07/2002';
  double _rating = 0.0;
  int _matchesPlayed = 0;
  List<String> _sports = [];
  List<String> _locations = [];

  // Getters
  String get name => _name;
  String get phone => _phone;
  String get country => _country;
  String get birthDate => _birthDate;
  double get rating => _rating;
  int get matchesPlayed => _matchesPlayed;
  List<String> get sports => List.unmodifiable(_sports);
  List<String> get locations => List.unmodifiable(_locations);

  // Setters
  void updateProfile({
    String? name,
    String? phone,
    String? country,
    String? birthDate,
    List<String>? sports,
    List<String>? locations,
  }) {
    if (name != null) _name = name;
    if (phone != null) _phone = phone;
    if (country != null) _country = country;
    if (birthDate != null) _birthDate = birthDate;
    if (sports != null) _sports = List.from(sports);
    if (locations != null) _locations = List.from(locations);
  }

  // Deportes disponibles
  static const List<String> availableSports = [
    'Fútbol',
    'Básquet',
    'Tenis',
    'Pádel',
    'Vóley',
    'Rugby',
    'Hockey',
    'Handball',
  ];

  // Ubicaciones disponibles
  static const List<String> availableLocations = [
    'Flores',
    'Saavedra',
    'Palermo',
    'Belgrano',
    'Villa Crespo',
    'San Telmo',
    'La Boca',
    'Recoleta',
    'Barracas',
    'Caballito',
  ];
}