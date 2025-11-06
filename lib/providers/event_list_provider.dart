import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/services/event_service.dart';

/// Provides event list loading with filtering and pagination helpers.
///
/// Wraps [EventService] to retrieve different event collections and
/// exposes loading/error state via [ChangeNotifier].
class EventListProvider with ChangeNotifier {
  final EventService _eventService;

  EventListProvider({EventService? eventService})
      : _eventService = eventService ?? EventService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Event> _events = [];


  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Event> get events => List.unmodifiable(_events);

  /// Loads events using an optional [queryString] for filtering/sorting.
  /// Returns a copy of the loaded events list.
  Future<List<Event>> loadEvents({String? queryString}) async {
    _isLoading = true;
    _errorMessage = null;
    _events = [];
    notifyListeners();

    try {
      _events = await _eventService.fetchEvents( queryString: queryString);
      return List.from(_events);
    } catch (e) {
      _errorMessage = 'Error cargando los eventos';
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Loads near events with pagination support.
  Future<Map<String, dynamic>> loadNearEventsPaginated(
      String userId, {
        int page = 0,
        int limit = 10,
        String? queryString = "",
      }) async {
    try {
      final events = await _eventService.fetchNearEvents(
        userId, 
        queryString: queryString,
        page: page,
        limit: limit,
      );
      final hasMore = events.length >= limit;

      return {
        'events': List<Event>.from(events),
        'hasMore': hasMore,
        'page': page,
        'limit': limit,
      };
    } catch (e) {
      _errorMessage = 'Error cargando eventos cercanos';
      return {
        'events': <Event>[],
        'hasMore': false,
        'page': page,
        'limit': limit,
      };
    }
  }


  /// Loads events created by a given [userId] with pagination.
  /// Optional [extraQuery] is appended to the base query string.
  Future<Map<String, dynamic>> loadEventsByUserPaginated(
      String userId, {
        int page = 0,
        int limit = 20,
        String? extraQuery,
      }) async {
    try {
      String queryString = 'userId=$userId&page=$page&limit=$limit';

      if (extraQuery != null && extraQuery.isNotEmpty) {
        queryString += '&$extraQuery';
      }
      final events = await _eventService.fetchEvents(queryString: queryString);

      final hasMore = events.length >= limit;

      return {
        'events': List<Event>.from(events),
        'hasMore': hasMore,
        'page': page,
        'limit': limit,
      };
    } catch (e) {
      _errorMessage = 'Error cargando los eventos';
      return {
        'events': <Event>[],
        'hasMore': false,
        'page': page,
        'limit': limit,
      };
    }
  }


  /// Loads events where [userId] participates (pending or accepted) with pagination.
  /// Optional [extraQuery] is appended to the base query string.
  Future<Map<String, dynamic>> loadEventsByParticipationPaginated(
      String userId, {
        int page = 0,
        int limit = 20,
        String? extraQuery,
      }) async {
    try {
      String queryString = 'participantId=$userId&page=$page&limit=$limit';

      if (extraQuery != null && extraQuery.isNotEmpty) {
        queryString += '&$extraQuery';
      }
      final events = await _eventService.fetchEvents(queryString: queryString);

      final hasMore = events.length >= limit;

      return {
        'events': List<Event>.from(events),
        'hasMore': hasMore,
        'page': page,
        'limit': limit,
      };
    } catch (e) {
      _errorMessage = 'Error cargando los eventos';
      return {
        'events': <Event>[],
        'hasMore': false,
        'page': page,
        'limit': limit,
      };
    }
  }
}
