
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/models/sport.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

/// Service for retrieving available sports using authenticated requests.
class SportService {
  static final SportService _instance = SportService._internal();
  factory SportService({http.Client? httpClient, SecureStore? secureStore}) {
    if (httpClient != null) {
      _instance._httpClient = httpClient;
    }
    if (secureStore != null) {
      _instance._secureStore = secureStore;
    }
    return _instance;
  }
  SportService._internal()
      : _httpClient = http.Client(),
        _secureStore = SecureStore();

  final Logger _logger = Logger('SportService');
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

  /// Fetches available sports. Returns empty list on failure.
  Future<List<Sport>> fetchSports() async {
    final token = await _getToken();
    if (token == null) {
      _logger.severe('Token not found, cannot authenticate request');
      return [];
    }

    final apiUrl = _apiUrl;
    if (apiUrl == null) {
      _logger.severe('API_URL not found in environment');
      return [];
    }

    final url = Uri.parse('$apiUrl/sports');
    try {
      final response = await _httpClient.get(
        url,
        headers: {
          'C-api-key': token,
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        _logger.severe('Error fetching sports: ${response.statusCode}');
        return [];
      }

      try {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((item) => Sport(id: item['id'], name: item['name'])).toList();
      } catch (e) {
        _logger.severe('Error parsing sports data: $e');
        return [];
      }
    } catch (error, stackTrace) {
      _logger.severe('Network error fetching sports', error, stackTrace);
      return [];
    }
  }

}

