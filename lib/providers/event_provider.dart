import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/services/event_service.dart';

/// Provides loading and mutation operations for a single [Event].
///
/// Wraps [EventService] and exposes state via [ChangeNotifier].
class EventProvider with ChangeNotifier {
  final EventService _eventService;

  EventProvider({EventService? eventService})
      : _eventService = eventService ?? EventService();

  bool _isLoading = false;
  String? _errorMessage;
  Event? _event;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Event? get event => _event;

  /// Clears current event and error/loading state and notifies listeners.
  void clear() {
    _event = null;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  /// Loads an event by [eventId] and updates [event], [isLoading] and [errorMessage].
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

  /// Creates an event using the legacy flow.
  /// Returns true on success and sets [event] to the created object.
  Future<bool> createEventOld(Event event) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _eventService.createEventOld(event);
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

  /// Creates an event from raw [eventData]. Returns the created event payload.
  Future<Map<String, dynamic>> createEvent(Map<String, dynamic> eventData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      Map<String, dynamic> createdEvent = await _eventService.createEvent(eventData);
      return createdEvent;
    } catch (e) {
      _errorMessage = 'Error creando el evento';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates an existing event, optionally changing [description] or [duration].
  Future<bool> updateEvent({
    required int eventId,
    required String schedule,
    String? description,
    int? duration,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _eventService.updateEvent(
        eventId: eventId,
        schedule: schedule,
        description: description,
        duration: duration,
      );

      if (success) {
        if (_event != null && _event!.id == eventId) {
          await loadEvent(eventId.toString());
        }
      } else {
        _errorMessage = 'Error actualizando evento';
      }

      return success;
    } catch (e) {
      _errorMessage = 'Error actualizando evento: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}
