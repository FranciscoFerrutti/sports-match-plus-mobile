import 'package:sportsmatch_plus/models/user.dart';

class UserService {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  // Usuario actual (temporal, se resetea al reiniciar la app)
  User _currentUser = User.defaultUser();

  // Getter para el usuario actual
  User get currentUser => _currentUser;

  void updateUser({
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    String? country,
    String? birthDate,
    List<String>? sports,
    List<String>? locations,
    String? profileImageUrl,
  }) {
    _currentUser = _currentUser.copyWith(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      country: country,
      birthDate: birthDate,
      sports: sports,
      locations: locations,
      profileImageUrl: profileImageUrl,
      updatedAt: DateTime.now(),
    );
  }

  void updateStats({
    Map<String, dynamic>? rating,
    int? matchesPlayed,
  }) {
    _currentUser = _currentUser.copyWith(
      rating: rating,
      matchesPlayed: matchesPlayed,
      updatedAt: DateTime.now(),
    );
  }

  void addSport(String sport) {
    if (!_currentUser.hasSport(sport)) {
      final updatedSports = List<String>.from(_currentUser.sports)..add(sport);
      updateUser(sports: updatedSports);
    }
  }

  void removeSport(String sport) {
    final updatedSports = List<String>.from(_currentUser.sports)..remove(sport);
    updateUser(sports: updatedSports);
  }


  void addLocation(String location) {
    if (!_currentUser.hasLocation(location)) {
      final updatedLocations = List<String>.from(_currentUser.locations)..add(location);
      updateUser(locations: updatedLocations);
    }
  }

  void removeLocation(String location) {
    final updatedLocations = List<String>.from(_currentUser.locations)..remove(location);
    updateUser(locations: updatedLocations);
  }

  // login (simulado)
  bool login(String email, String password) {
    // TODO auth
    return email.isNotEmpty && password.isNotEmpty;
  }

  void logout() {
    _currentUser = User.defaultUser();
  }

  void resetUser() {
    _currentUser = User.defaultUser();
  }

  //para verificar si el usuario está logueado (simulado)
  bool get isLoggedIn => _currentUser.id != 'default_user' || _currentUser.isComplete;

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

  // Países disponibles
  static const List<String> availableCountries = [
    'Argentina',
    'Brasil',
    'Chile',
    'Uruguay',
    'Paraguay',
    'Bolivia',
    'Perú',
    'Colombia',
    'Venezuela',
    'Ecuador',
  ];
}