import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/services/event_service.dart';

class EventProvider with ChangeNotifier {
  final EventService _eventService = EventService();

  bool _isLoading = false;
  String? _errorMessage;
  Event? _event;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Event? get event => _event;

  Future<void> loadEvent(String eventId) async {
    _isLoading = true;
    _errorMessage = null;
    _event = null;
    notifyListeners();

    try {
      _event = await _eventService.fetchEventById(eventId);
    } catch (e) {
      _errorMessage = 'Error cargando el evento';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createEvent(Event event) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _eventService.createEvent(event);
      if (success) {
        _event = event; // Update the current event with the newly created one
      }
      return success;
    } catch (e) {
      _errorMessage = 'Error creando el evento';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}
