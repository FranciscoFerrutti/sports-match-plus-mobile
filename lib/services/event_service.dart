import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

class EventService {
  static final EventService _instance = EventService._internal();
  factory EventService() => _instance;
  EventService._internal();

  final Logger _logger = Logger('EventService');
  final String? _apiUrl = dotenv.env[EnvKeys.API_URL_KEY];
  final SecureStore _secureStore = SecureStore();

  Future<String?> _getToken() async {
    final token = await _secureStore.getToken();
    if (token == null || token.isEmpty) {
      _logger.severe('Authentication token is null or empty');
      return null;
    }
    return token;
  }

  Future<http.Response?> _authenticatedFetch(String endpoint, {
    String method = 'GET',
    Map<String, String>? headers,
    dynamic body,
  }) async {
    final token = await _getToken();
    if (token == null) {
      _logger.severe('Token not found, cannot authenticate request');
      return null;
    }

    final url = Uri.parse('$_apiUrl$endpoint');
    final response = http.Request(method, url)
      ..headers.addAll({
        'C-api-key': token,
        'Content-Type': 'application/json',
        if (headers != null) ...headers,
      })
      ..body = body != null ? jsonEncode(body) : '';

    final streamed = await response.send();
    return await http.Response.fromStream(streamed);
  }

  // Future<List<Event>> fetchEvents(String userId, {String? queryString}) async {
  //   final endpoint = '/events?userId=$userId&${queryString != null ? '&$queryString' : ''}&limit=200';
  //   final response = await _authenticatedFetch(endpoint);
  //
  //   if (response == null || response.statusCode >= 400) {
  //     _logger.severe('Error fetching events: ${response?.statusCode}');
  //     return [];
  //   }
  //
  //   try {
  //     final json = jsonDecode(response.body);
  //     final items = json['items'] as List;
  //     return items.map((e) => Event.fromJson(e)).toList();
  //   } catch (e) {
  //     _logger.severe('Failed to decode JSON: $e');
  //     return [];
  //   }
  // }

  Future<List<Event>> fetchEvents( {String? queryString}) async {

    final endpoint = '/events?${queryString != null ? '&$queryString' : ''}';
    print(' Full URL: $_apiUrl$endpoint');
    final response = await _authenticatedFetch(endpoint);

    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error fetching events: ${response?.statusCode}');
      return [];
    }

    try {
      dynamic json;
      try {
        json = jsonDecode(response.body);
      } catch (e) {
        throw Exception('Invalid JSON response');
      }

      List<dynamic> itemsList = [];

      if (json is List) {

        itemsList = json;
      } else if (json is Map) {


        if (json.containsKey('items')) {

          itemsList = json['items'] as List;
        } else if (json.containsKey('events')) {

          itemsList = json['events'] as List;
        } else if (json.containsKey('data')) {

          itemsList = json['data'] as List;
        } else {
          for (var key in json.keys) {
            if (json[key] is List) {

              itemsList = json[key] as List;
              break;
            }
          }
        }
      }



      final events = <Event>[];
      for (var i = 0; i < itemsList.length; i++) {
        try {
          final event = Event.fromJson(itemsList[i]);
          events.add(event);
        } catch (e, stackTrace) {
          _logger.severe('Failed to parse event $i: $e', e, stackTrace);
          return [];
        }
      }

      return events;
    } catch (e, stackTrace) {
      throw Exception('Failed to decode events data: $e');
    }
  }

  Future<List<Event>> fetchEventsByUser(String userId, {String? queryString}) async {

    final endpoint = '/events?userId=$userId&${queryString != null ? '&$queryString' : ''}';
    print(' Full URL: $_apiUrl$endpoint');
    final response = await _authenticatedFetch(endpoint);

    if (response == null || response.statusCode >= 400) {
           _logger.severe('Error fetching events: ${response?.statusCode}');
           return [];
    }

    try {
      dynamic json;
      try {
        json = jsonDecode(response.body);
      } catch (e) {
        throw Exception('Invalid JSON response');
      }

      List<dynamic> itemsList = [];

      if (json is List) {

        itemsList = json;
      } else if (json is Map) {


        if (json.containsKey('items')) {

          itemsList = json['items'] as List;
        } else if (json.containsKey('events')) {

          itemsList = json['events'] as List;
        } else if (json.containsKey('data')) {

          itemsList = json['data'] as List;
        } else {
          for (var key in json.keys) {
            if (json[key] is List) {

              itemsList = json[key] as List;
              break;
            }
          }
        }
      }



      final events = <Event>[];
      for (var i = 0; i < itemsList.length; i++) {
        try {
          final event = Event.fromJson(itemsList[i]);
          events.add(event);
        } catch (e, stackTrace) {
          _logger.severe('Failed to parse event $i: $e', e, stackTrace);
          return [];
        }
      }

      return events;
    } catch (e, stackTrace) {
      throw Exception('Failed to decode events data: $e');
    }
  }

  /// Fetch events created by user with pagination
  /// userId can be a String like "1" or "123"
  Future<Map<String, dynamic>> fetchUserCreatedEvents({
    required String userId, // 🔧 Changed from int to String
    int page = 0,
    int limit = 20,
  }) async {

    final endpoint = '/events?userId=$userId&page=$page&limit=$limit';
    print(' Full URL: $_apiUrl$endpoint');
    final response = await _authenticatedFetch(endpoint);

    if (response == null) {
      throw Exception('No response from server');
    }

    if (response.statusCode >= 400) {
      throw Exception('Server error: ${response.statusCode}');
    }

    try {
      dynamic json;
      try {
        json = jsonDecode(response.body);
      } catch (e) {
        throw Exception('Invalid JSON response');
      }

      List<dynamic> itemsList = [];

      if (json is List) {

        itemsList = json;
      } else if (json is Map) {


        if (json.containsKey('items')) {

          itemsList = json['items'] as List;
        } else if (json.containsKey('events')) {

          itemsList = json['events'] as List;
        } else if (json.containsKey('data')) {

          itemsList = json['data'] as List;
        } else {
          for (var key in json.keys) {
            if (json[key] is List) {

              itemsList = json[key] as List;
              break;
            }
          }
        }
      }



      final events = <Event>[];
      for (var i = 0; i < itemsList.length; i++) {
        try {
          final event = Event.fromJson(itemsList[i]);
          events.add(event);
        } catch (e, stackTrace) {
          _logger.severe('Failed to parse event $i: $e', e, stackTrace);
        }
      }


      return {
        'events': events,
        'total': json is Map ? (json['total'] ?? events.length) : events.length,
        'page': json is Map ? (json['page'] ?? page) : page,
        'limit': json is Map ? (json['limit'] ?? limit) : limit,
      };
    } catch (e, stackTrace) {
      throw Exception('Failed to decode events data: $e');
    }
  }

  /// Fetch events where user is participant with pagination
  Future<Map<String, dynamic>> fetchUserParticipatingEvents({
    required String userId, // 🔧 Changed from int to String
    int page = 0,
    int limit = 20,
  }) async {

    final endpoint = '/events?participantId=$userId&page=$page&limit=$limit';
    print(' Full URL: $_apiUrl$endpoint');

    final response = await _authenticatedFetch(endpoint);

    if (response == null) {

      throw Exception('No response from server');
    }

    if (response.statusCode >= 400) {
      throw Exception('Server error: ${response.statusCode}');
    }

    try {
      dynamic json;
      try {
        json = jsonDecode(response.body);
      } catch (e) {
        throw Exception('Invalid JSON response');
      }

      List<dynamic> itemsList = [];

      if (json is List) {
        itemsList = json;
      } else if (json is Map) {

        if (json.containsKey('items')) {
          itemsList = json['items'] as List;
        } else if (json.containsKey('events')) {
          itemsList = json['events'] as List;
        } else if (json.containsKey('data')) {
          itemsList = json['data'] as List;
        } else {
          for (var key in json.keys) {
            if (json[key] is List) {
              itemsList = json[key] as List;
              break;
            }
          }
        }
      }

      final events = <Event>[];
      for (var i = 0; i < itemsList.length; i++) {
        try {
          final event = Event.fromJson(itemsList[i]);
          events.add(event);
        } catch (e, stackTrace) {
          print('💥 Failed to parse event $i: $e');
        }
      }


      return {
        'events': events,
        'total': json is Map ? (json['total'] ?? events.length) : events.length,
        'page': json is Map ? (json['page'] ?? page) : page,
        'limit': json is Map ? (json['limit'] ?? limit) : limit,
        'hasMore': events.length >= limit,
      };
    } catch (e, stackTrace) {
      throw Exception('Failed to decode events data: $e');
    }

  }


  Future<Event> fetchEventById(String eventId) async {
    final endpoint = '/events/$eventId';
    final response = await _authenticatedFetch(endpoint);

    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error fetching event by ID: ${response?.statusCode}');
      throw Exception('Failed to fetch event');
    }

    try {
      final json = jsonDecode(response.body);
      return Event.fromJson(json);
    } catch (e) {
      _logger.severe('Failed to decode JSON: $e');
      throw Exception('Failed to decode event data');
    }
  }

  Future<bool> createEventOld(Event event) async {
    final endpoint = '/events';
    final eventJson = event.toJson();
    final response = await _authenticatedFetch(endpoint, method: 'POST', body: eventJson);

    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error creating event: ${response?.statusCode}');
      return false;
    }

    return true;
  }

  /// Crea un nuevo evento y devuelve los datos del evento creado como un mapa.
  /// Lanza una excepción si la creación del evento falla o si la respuesta no se puede decodificar.
  ///
  /// @param eventData Mapa con los datos del evento a crear.
  ///
  /// @return Map\<String, dynamic\> con los datos del evento creado.
  ///
  Future<Map<String, dynamic>> createEvent(Map<String, dynamic> eventData) async {
    final endpoint = '/events';
    final response = await _authenticatedFetch(endpoint, method: 'POST', body: eventData);

    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error creating event: ${response?.statusCode}');
      throw Exception('Failed to create event');
    }

    try {
      final json = jsonDecode(response.body);
      return json as Map<String, dynamic>;
    } catch (e) {
      _logger.severe('Failed to decode JSON: $e');
      throw Exception('Failed to decode create event response');
    }
  }
}