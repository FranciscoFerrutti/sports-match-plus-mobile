import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

/// Service for creating payments and returning the `init_point` URI.
class PaymentService {
  static final PaymentService _instance = PaymentService._internal();
  factory PaymentService({http.Client? httpClient, SecureStore? secureStore}) {
    if (httpClient != null) {
      _instance._httpClient = httpClient;
    }
    if (secureStore != null) {
      _instance._secureStore = secureStore;
    }
    return _instance;
  }
  PaymentService._internal()
      : _httpClient = http.Client(),
        _secureStore = SecureStore();

  final Logger _logger = Logger('PaymentService');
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

  /// Creates a payment for a [reservationId].
  /// Returns a validated `init_point` [Uri] or null on error.
  Future<Uri?> createPayment(String reservationId) async {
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

    final url = Uri.parse('$apiUrl/payments');
    try {
      final response = await _httpClient.post(
        url,
        headers: {'C-api-key': token, 'Content-Type': 'application/json'},
        body: jsonEncode(<String, String>{'reservationId': reservationId}),
      );

      if (response.statusCode != 200) {
        _logger.severe('Error creating payment: ${response.statusCode}');
        return null;
      }

      try {
        final dynamic data = jsonDecode(response.body);
        if (data is! Map || data['init_point'] is! String) {
          _logger.severe('init_point missing in payment response');
          return null;
        }

        final initPoint = data['init_point'] as String;
        final uri = Uri.tryParse(initPoint);
        final isValid = uri != null &&
            uri.hasScheme &&
            uri.host.isNotEmpty &&
            (uri.scheme == 'https' || uri.scheme == 'http');

        if (!isValid) {
          _logger.severe('Invalid init_point URI: $initPoint');
          return null;
        }


        return uri;
      } catch (e, stackTrace) {
        _logger.severe('Error parsing payment response JSON', e, stackTrace);
        return null;
      }
    } catch (error, stackTrace) {
      _logger.severe('Network error creating payment', error, stackTrace);
      return null;
    }
  }
}
