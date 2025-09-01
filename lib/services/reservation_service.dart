import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

class ReservationService {
  static final ReservationService _instance = ReservationService._internal();
  factory ReservationService() => _instance;
  ReservationService._internal();

  final Logger _logger = Logger('ReservationService');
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

    final url = Uri.parse('$_apiUrl$endpoint');
    final request = http.Request(method, url)
      ..headers.addAll({
        'C-api-key': token,
        'Content-Type': 'application/json',
        if (headers != null) ...headers,
      });

    if (body != null) {
      request.body = jsonEncode(body);
    }

    final streamed = await request.send();
    return await http.Response.fromStream(streamed);
  }

  /// Crear una nueva reserva
  Future<Map<String, dynamic>?> createReservation({
    required String eventId,
    required String fieldId,
    required String slotId,
  }) async {
    final endpoint = '/reservations/event/$eventId';

    final response = await _authenticatedFetch(
      endpoint,
      method: 'POST',
      body: {
        'fieldId': fieldId,
        'slotIds': [slotId],
      },
    );

    if (response == null || !response.statusCode.toString().startsWith('2')) {
      _logger.severe('Error creating reservation: ${response?.statusCode}');
      throw Exception('Failed to create reservation');
    }

    try {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      _logger.severe('Failed to decode reservation response: $e');
      throw Exception('Invalid reservation response');
    }
  }

  /// Obtener reservas de un evento
  Future<List<Map<String, dynamic>>> fetchReservationsByEvent(String eventId) async {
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
        return data.map((e) => e as Map<String, dynamic>).toList();
      }
      _logger.warning('Reservations response is not a list');
      return [];
    } catch (e) {
      _logger.severe('Error decoding reservations JSON: $e');
      return [];
    }
  }

  /// Cancelar una reserva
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
