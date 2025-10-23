import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

class PaymentService {
  static final PaymentService _instance = PaymentService._internal();
  factory PaymentService() => _instance;
  PaymentService._internal();

  final Logger _logger = Logger('PaymentService');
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

  Future<Uri?> createPayment(String reservationId) async {
    final token = await _getToken();
    if (token == null) {
      _logger.severe('Token not found, cannot authenticate request');
      return null;
    }

    final url = Uri.parse('$_apiUrl/payments');
    final response = await http.post(
      url,
      headers: {'C-api-key': token, 'Content-Type': 'application/json'},
      body: jsonEncode(<String, String>{'reservationId': reservationId})
    );

    if (response.statusCode != 200) {
      _logger.severe('Error creating payment: ${response.statusCode}');
      return null;
    }

    try {
      final dynamic data = jsonDecode(response.body);
      return Uri.parse(data['init_point']);
    } catch (e) {
      _logger.severe('Error parsing sports data: $e');
      return null;
    }
  }
}
