import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/constants/event_status.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

/// Service for listing, retrieving, creating, and updating events.
/// Handles authenticated HTTP requests and normalizes responses.
class EventService {
  static final EventService _instance = EventService._internal();
  factory EventService({http.Client? httpClient, SecureStore? secureStore}) {
    if (httpClient != null) {
      _instance._httpClient = httpClient;
    }
    if (secureStore != null) {
      _instance._secureStore = secureStore;
    }
    return _instance;
  }
  EventService._internal()
      : _httpClient = http.Client(),
        _secureStore = SecureStore();

  final Logger _logger = Logger('EventService');
  String? get _apiUrl => dotenv.env[EnvKeys.API_URL_KEY];
  SecureStore _secureStore;
  http.Client _httpClient;

  /// Retrieves the auth token from secure storage.
  Future<String?> _getToken() async {
    final token = await _secureStore.getToken();
    if (token == null || token.isEmpty) {
      _logger.severe('Authentication token is null or empty');
      return null;
    }
    return token;
  }

  /// Sends an authenticated request to `[API_URL][endpoint]`.
  /// Returns a response or null on configuration/network issues.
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

    final apiUrl = _apiUrl;
    if (apiUrl == null) {
      _logger.severe('API_URL not found in environment');
      return null;
    }

    final url = Uri.parse('$apiUrl$endpoint');
    final request = http.Request(method, url)
      ..headers.addAll({
        'C-api-key': token,
        'Content-Type': 'application/json',
        if (headers != null) ...headers,
      })
      ..body = body != null ? jsonEncode(body) : '';

    try {
      final streamed = await _httpClient.send(request);
      return await http.Response.fromStream(streamed);
    } catch (error, stackTrace) {
      _logger.severe('Network error during $method $endpoint', error, stackTrace);
      return null;
    }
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

  /// Fetches events with an optional [queryString].
  /// Returns a normalized list regardless of payload shape.
  Future<List<Event>> fetchEvents( {String? queryString}) async {

    final endpoint = '/events?${queryString != null ? '&$queryString' : ''}';

    final response = await _authenticatedFetch(endpoint);

    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error fetching events: ${response?.statusCode}');
      return [];
    }

    try {
      dynamic json;
      try {
        json = jsonDecode(response.body);
      } catch (e, stackTrace) {
        _logger.severe('Invalid JSON response while fetching events', e, stackTrace);
        return [];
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
      _logger.severe('Failed to decode events data', e, stackTrace);
      return [];
    }
  }

  /// Fetch near events similar to React Native implementation with pagination support
/// Fetches near events applying pagination and filters out finalized or full events.
Future<List<Event>> fetchNearEvents(String userId, {
    String? queryString = "",
    int page = 0,
    int limit = 10,
  }) async {
    try {
      // Build the query string with userId, filterOut=true, and pagination
      final additionalParams = queryString != null && queryString.isNotEmpty ? '&$queryString' : '';
      final baseQueryString = 'filterOut=true$additionalParams&page=$page&limit=$limit';
      final events = await fetchEvents(queryString: baseQueryString);

      if (events.isEmpty) {
        return [];
      }

      // Filter events based on remaining > 0 and status !== FINALIZED
      final filteredEvents = events.where((event) {
        return event.remaining > 0 && event.status != EventStatus.FINALIZED.value;
      }).toList();

      return filteredEvents;
    } catch (err) {
      _logger.severe('🚨 Error en fetchNearEvents:', err);
      return [];
    }
  }

  /// Retrieves a single event by [eventId]. Throws on error.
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

  /// Creates an event using the typed [Event] model. Returns true on success.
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
  /// Creates a new event from [eventData]. Returns decoded payload or throws on failure.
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

  /// Actualizar un evento existente
  /// Updates an existing event identified by [eventId]. Returns true on success.
  Future<bool> updateEvent({
    required int eventId,
    required String schedule,
    String? description,
    int? duration,
  }) async {
    final token = await _getToken();
    if (token == null) {
      _logger.severe('Token not found, cannot authenticate request');
      return false;
    }
    final apiUrl = _apiUrl;
    if (apiUrl == null) {
      _logger.severe('API_URL not found in environment');
      return false;
    }

    final url = Uri.parse('$apiUrl/events/$eventId');
    try {
      final response = await _httpClient.patch(
        url,
        headers: {
          'C-api-key': token,
          'c-api-key': token,
          'Content-Type': 'application/json',
          'x-auth-type': 'user',
        },
        body: jsonEncode({
          'schedule': schedule,
          if (description != null) 'description': description,
          if (duration != null) 'duration': duration,
        }),
      );

      if (response.statusCode == 200) {
        _logger.info('✅ Event updated successfully');
        return true;
      } else {
        _logger.severe('❌ Error updating event: ${response.statusCode}');
        return false;
      }
    } catch (error, stackTrace) {
      _logger.severe('❌ Network error updating event', error, stackTrace);
      return false;
    }
  }
}
