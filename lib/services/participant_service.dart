import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/constants/event_status.dart';
import 'package:sportsmatch_plus/models/participant.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

/// Service for participant operations: join, accept, list, quit, and remove.
class ParticipantService {
  static final ParticipantService _instance = ParticipantService._internal();
  factory ParticipantService({http.Client? httpClient, SecureStore? secureStore}) {
    if (httpClient != null) {
      _instance._httpClient = httpClient;
    }
    if (secureStore != null) {
      _instance._secureStore = secureStore;
    }
    return _instance;
  }
  ParticipantService._internal()
      : _httpClient = http.Client(),
        _secureStore = SecureStore();

  final Logger _logger = Logger('ParticipantService');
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
  Future<http.Response?> _authenticatedFetch(
    String endpoint, {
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

  /// Joins a new event as a participant (creates a pending request).
  Future<bool> joinNewEvent(String eventId, String userId) async {
    _logger.info('Joining event $eventId as user $userId');
    final endpoint = '/events/$eventId/participants';
    final response = await _authenticatedFetch(
      endpoint,
      method: 'POST',
      body: {'userId': userId},
    );

    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error joining event: ${response?.statusCode}');
      return false;
    }

    _logger.info('Successfully joined event');
    return true;
  }

  /// Accepts a participant request (owner action).
  Future<bool> acceptParticipant(String eventId, String userId) async {
    _logger.info('Accepting participant $userId for event $eventId');
    final endpoint = '/events/$eventId/participants/$userId';
    final response = await _authenticatedFetch(
      endpoint,
      method: 'PUT',
      headers: {
        'x-auth-type': 'user',
      },
      body: {'status': true},
    );

    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error accepting participant: ${response?.statusCode}');
      return false;
    }

    _logger.info('Successfully accepted participant');
    return true;
  }

  /// Fetches participants for an event.
  /// If [status] is FINALIZED, only accepted participants are returned.
  Future<List<Participant>> fetchParticipants(
    String eventId, {
    EventStatus? status,
  }) async {
    _logger.info('Fetching participants for event $eventId');
    String queryParams = '';
    
    if (status == EventStatus.FINALIZED) {
      queryParams = '?status=accepted';
    }

    final endpoint = '/events/$eventId/participants$queryParams';
    final response = await _authenticatedFetch(endpoint);

    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error fetching participants: ${response?.statusCode}');
      return [];
    }

    try {
      final json = jsonDecode(response.body);
      
      // Handle both array and object with array property
      List<dynamic> participantsList;
      if (json is List) {
        participantsList = json;
      } else if (json is Map && json.containsKey('participants')) {
        participantsList = json['participants'] as List;
      } else if (json is Map && json.containsKey('items')) {
        participantsList = json['items'] as List;
      } else {
        _logger.warning('Unexpected JSON structure for participants');
        return [];
      }

      return participantsList
          .map((p) => Participant.fromJson(p as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _logger.severe('Failed to decode participants JSON: $e');
      return [];
    }
  }

  /// Quits/leaves an event (participant action).
  Future<bool> quitEvent(String eventId, String userId) async {
    _logger.info('Removing user $userId from event $eventId');
    final endpoint = '/events/$eventId/participants/$userId';
    final response = await _authenticatedFetch(
      endpoint,
      method: 'DELETE',
      headers: {
        'x-auth-type': 'user',
      },
    );

    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error quitting event: ${response?.statusCode}');
      return false;
    }

    _logger.info('Successfully quit event');
    return true;
  }

  /// Removes a participant as owner (owner action).
  Future<bool> removeParticipantAsOwner(String eventId, String userId) async {
    _logger.info('Owner removing participant $userId from event $eventId');
    final endpoint = '/events/$eventId/participants/$userId';
    final response = await _authenticatedFetch(
      endpoint,
      method: 'DELETE',
      headers: {
        'x-auth-type': 'user',
      },
    );

    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error removing participant: ${response?.statusCode}');
      return false;
    }

    _logger.info('Successfully removed participant');
    return true;
  }
}

