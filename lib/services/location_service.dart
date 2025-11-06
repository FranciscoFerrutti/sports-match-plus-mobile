import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

/// Service to fetch user-related locations using authenticated requests.
class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService({http.Client? httpClient, SecureStore? secureStore}) {
    if (httpClient != null) {
      _instance._httpClient = httpClient;
    }
    if (secureStore != null) {
      _instance._secureStore = secureStore;
    }
    return _instance;
  }
  LocationService._internal()
      : _httpClient = http.Client(),
        _secureStore = SecureStore();

  final Logger _logger = Logger('LocationService');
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
  /// Returns the response or null on configuration/network issues.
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

  /// Fetches locations for a [userId]. Optional [queryString] is appended.
  /// Returns a list of location strings or empty on error.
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
