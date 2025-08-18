import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  final Logger _logger = Logger('LocationService');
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

  Future<List<String>> fetchLocations(String userId, {String? queryString}) async {
    final endpoint = '/locations?userId=$userId&filterOut=true${queryString != null ? '&$queryString' : ''}&limit=200';
    final response = await _authenticatedFetch(endpoint);

    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error fetching locations: ${response?.statusCode}');
      return [];
    }

    try {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((location) => location.toString()).toList();
    } catch (e) {
      _logger.severe('Error parsing locations data: $e');
      return [];
    }
  }

}
