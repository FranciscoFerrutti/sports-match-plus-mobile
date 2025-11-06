import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/models/club.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/models/user.dart';

/// Resolves and exposes the owner (user or club) of a given Event.
///
/// The event is expected to already include `userOwner` or `clubOwner`.
/// Provides loading/error state and a helper to get the owner's name.
class EventOwnerProvider with ChangeNotifier {
  final Logger _logger = Logger('EventOwnerProvider');

  bool _isLoading = false;
  String? _errorMessage;
  Event? _event;
  User? _user;
  Club? _club;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Event? get event => _event;
  User? get user => _user;
  Club? get club => _club;

  /// Carga el dueño (usuario o club) a partir de un evento.
/// Loads the event owner (user or club) from the given [event].
Future<void> loadOwner(Event event) async {
    _logger.info('Loading owner for event ${event.id}');
    _isLoading = true;
    _errorMessage = null;
    _event = event;
    _user = null;
    _club = null;
    notifyListeners();

    try {
      // En este caso no hay que ir a la API porque el Event ya trae userOwner/clubOwner
      if (event.organizerType == OrganizerType.USER) {
        if (event.userOwner != null) {
          _user = event.userOwner;
          _logger.info('User owner loaded: ${_user!.firstName} ${_user!.lastName}');
        } else {
          throw Exception('El evento no contiene información de usuario dueño');
        }
      } else if (event.organizerType == OrganizerType.CLUB) {
        if (event.clubOwner != null) {
          _club = event.clubOwner;
          _logger.info('Club owner loaded: ${_club!.name}');
        } else {
          throw Exception('El evento no contiene información de club dueño');
        }
      }
    } catch (e, stacktrace) {
      _errorMessage = 'Error cargando dueño del evento';
      _logger.severe(_errorMessage, e, stacktrace);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Devuelve el nombre del dueño según corresponda
/// Returns a human-friendly owner name based on resolved user/club.
String getOwnerName() {
    if (_user != null) {
      return '${_user!.firstName} ${_user!.lastName}';
    } else if (_club != null) {
      return _club!.name;
    } else {
      return 'Desconocido';
    }
  }
}
