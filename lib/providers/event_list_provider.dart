import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/services/event_service.dart';

class EventListProvider with ChangeNotifier {
  final EventService _eventService = EventService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Event> _events = [];

  List<Event> _eventsCreated = [];
  List<Event> _eventsParticipating = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Event> get events => List.unmodifiable(_events);

  Future<List<Event>> loadEvents({String? queryString}) async {
    _isLoading = true;
    _errorMessage = null;
    _events = [];
    notifyListeners();

    try {
      _events = await _eventService.fetchEvents( queryString: queryString);
      return _events;
    } catch (e) {
      _errorMessage = 'Error cargando los eventos';
      return [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  Future<Map<String, dynamic>> loadEventsByUserPaginated(
      String userId, {
        int page = 0,
        int limit = 20,
        String? extraQuery,
      }) async {
    _isLoading = true;
    _errorMessage = null;
    if (page == 0) _eventsCreated = [];
    notifyListeners();

    try {
      String queryString = 'userId=$userId&page=$page&limit=$limit';

      if (extraQuery != null && extraQuery.isNotEmpty) {
        queryString += '&$extraQuery';
      }
      final events = await _eventService.fetchEvents(queryString: queryString);

      // You may need to get total/hasMore from the API if available
      final hasMore = events.length >= limit;

      if (page == 0) {
        _eventsCreated = events;
      } else {
        _eventsCreated.addAll(events);
      }

      return {
        'events': events,
        'hasMore': hasMore,
        'page': page,
        'limit': limit,
      };
    } catch (e) {
      _errorMessage = 'Error cargando los eventos';
      return {
        'events': [],
        'hasMore': false,
        'page': page,
        'limit': limit,
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  Future<Map<String, dynamic>> loadEventsByParticipationPaginated(
      String userId, {
        int page = 0,
        int limit = 20,
        String? extraQuery,
      }) async {
    _isLoading = true;
    _errorMessage = null;
    if (page == 0) _eventsParticipating = [];
    notifyListeners();

    try {
      String queryString = 'participantId=$userId&page=$page&limit=$limit';

      print(queryString);

      if (extraQuery != null && extraQuery.isNotEmpty) {
        queryString += '&$extraQuery';
      }
      final events = await _eventService.fetchEvents(queryString: queryString);

      // You may need to get total/hasMore from the API if available
      final hasMore = events.length >= limit;

      if (page == 0) {
        _eventsParticipating = events;
      } else {
        _eventsParticipating.addAll(events);
      }

      return {
        'events': events,
        'hasMore': hasMore,
        'page': page,
        'limit': limit,
      };
    } catch (e) {
      _errorMessage = 'Error cargando los eventos';
      return {
        'events': [],
        'hasMore': false,
        'page': page,
        'limit': limit,
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


}
