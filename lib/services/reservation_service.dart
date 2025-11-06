import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';
import 'package:sportsmatch_plus/models/reservation.dart';

/// Service for creating, listing, and canceling reservations.
class ReservationService {
  static final ReservationService _instance = ReservationService._internal();
  factory ReservationService({http.Client? httpClient, SecureStore? secureStore}) {
    if (httpClient != null) {
      _instance._httpClient = httpClient;
    }
    if (secureStore != null) {
      _instance._secureStore = secureStore;
    }
    return _instance;
  }
  ReservationService._internal()
      : _httpClient = http.Client(),
        _secureStore = SecureStore();

  final Logger _logger = Logger('ReservationService');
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
        'c-api-key': token, // lowercase variant for backends that are case-sensitive
        'Content-Type': 'application/json',
        if (headers != null) ...headers,
      });

    if (body != null) {
      request.body = jsonEncode(body);
    }

    try {
      final streamed = await _httpClient.send(request);
      return await http.Response.fromStream(streamed);
    } catch (error, stackTrace) {
      _logger.severe('Network error during $method $endpoint', error, stackTrace);
      return null;
    }
  }

  /// Creates a new reservation for [eventId] using [fieldId] and [slotIds].
  Future<bool> createReservation({
    required int eventId,
    required int fieldId,
    required List<int> slotIds,
  }) async {
    final endpoint = '/reservations/event/$eventId';
    final response = await _authenticatedFetch(
      endpoint,
      method: 'POST',
      body: {
        'fieldId': fieldId,
        'slotIds': slotIds,
      },
    );

    if (response == null || !response.statusCode.toString().startsWith('2')) {
      _logger.severe('Error creating reservation: ${response?.statusCode}');
      return false;
    }

    return true;
  }

  /// Fetches reservations for a given [eventId]. Returns empty list on error.
  Future<List<Reservation>> fetchReservationsByEvent(String eventId) async {
    final endpoint = '/reservations/event/$eventId';
    final response = await _authenticatedFetch(endpoint);

    if (response == null) {
      _logger.severe('Response is null while fetching reservations');
      return [];
    }

    if (response.statusCode == 403 || response.statusCode == 404) {
      _logger.warning('Reservations not found or forbidden for event $eventId');
      return [];
    }

    if (!response.statusCode.toString().startsWith('2')) {
      _logger.severe('Unexpected error fetching reservations: ${response.statusCode}');
      return [];
    }

    try {
      final data = jsonDecode(response.body);
      if (data is List) {
        return data.map((e) => Reservation.fromJson(e as Map<String, dynamic>)).toList();
      }
      _logger.warning('Reservations response is not a list');
      return [];
    } catch (e) {
      _logger.severe('Error decoding reservations JSON: $e');
      return [];
    }
  }

  /// Cancels a reservation by [reservationId]. Returns true on success.
  Future<bool> cancelReservation(String reservationId) async {
    final endpoint = '/reservations/$reservationId';

    _logger.info('📡 Sending DELETE request to cancel reservation $reservationId');

    final response = await _authenticatedFetch(
      endpoint,
      method: 'DELETE',
      headers: {'X-Auth-Type': 'user'},
    );

    if (response == null) {
      _logger.severe('Null response while canceling reservation');
      return false;
    }

    if (response.statusCode == 204) {
      _logger.info('✅ Reservation canceled successfully');
      return true;
    } else {
      _logger.severe('❌ Error canceling reservation: ${response.statusCode}');
      return false;
    }
  }
}
