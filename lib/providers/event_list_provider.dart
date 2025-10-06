import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/services/event_service.dart';

class EventListProvider with ChangeNotifier {
  final EventService _eventService = EventService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Event> _events = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Event> get events => List.unmodifiable(_events);

  Future<void> loadEvents(String userId, {String? queryString}) async {
    _isLoading = true;
    _errorMessage = null;
    _events = [];
    notifyListeners();

    try {
      _events = await _eventService.fetchEventsByUser(userId, queryString: queryString);
    } catch (e) {
      _errorMessage = 'Error cargando los eventos';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
