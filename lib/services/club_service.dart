// lib/services/club_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

import '../constants/env_keys.dart';
import '../models/club.dart';

/// Service for retrieving club data from the backend, with authenticated requests.
class ClubService {
  static final ClubService _instance = ClubService._internal();
  factory ClubService({http.Client? httpClient, SecureStore? secureStore}) {
    if (httpClient != null) {
      _instance._httpClient = httpClient;
    }
    if (secureStore != null) {
      _instance._secureStore = secureStore;
    }
    return _instance;
  }
  ClubService._internal()
      : _httpClient = http.Client(),
        _secureStore = SecureStore();

  final Logger _logger = Logger('ClubService');
  String? get _apiUrl => dotenv.env[EnvKeys.API_URL_KEY];
  SecureStore _secureStore;
  http.Client _httpClient;

  /// Retrieves the auth token from secure storage, logging an error if missing.
  Future<String?> _getToken() async {
    final token = await _secureStore.getToken();
    if (token == null || token.isEmpty) {
      _logger.severe('Authentication token is null or empty');
      return null;
    }
    return token;
  }

  /// Sends an authenticated request to `[API_URL][endpoint]`.
  /// Returns the [http.Response] or null on configuration/network issues.
  Future<http.Response?> _authenticatedFetch(
      String endpoint, {
        String method = 'GET',
        Map<String, String>? headers,
        dynamic body,
      }) async {
    final token = await _getToken();
    if (token == null) return null;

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

  /// Fetches a single [Club] by [clubId]. Returns null on error.
  Future<Club?> fetchClubById(int clubId) async {
    final response = await _authenticatedFetch('/clubs?clubId=$clubId');
    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error fetching club $clubId: ${response?.statusCode}');
      return null;
    }

    try {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return Club.fromJson(data);
    } catch (e) {
      _logger.severe('Error parsing club $clubId: $e');
      return null;
    }
  }

  /// Fetches all clubs. Returns empty list on error.
  Future<List<Club>> fetchClubs() async {
    final response = await _authenticatedFetch('/clubs');
    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error fetching clubs: ${response?.statusCode}');
      return [];
    }

    try {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Club.fromJson(json)).toList();
    } catch (e) {
      _logger.severe('Error parsing clubs list: $e');
      return [];
    }
  }

  /// Fetches clubs near a [location], optionally within a [radius].
  /// Returns empty list on error or unexpected payloads.
  Future<List<Club>> fetchNearClubs(String location, {int? radius}) async {
    final query = '/clubs?location=$location${radius != null ? '&radius=$radius' : ''}';
    final response = await _authenticatedFetch(query);

    if (response == null || response.statusCode >= 400) {
      _logger.severe('Error fetching near clubs: ${response?.statusCode}');
      return [];
    }

    try {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Club.fromJson(json)).toList();
    } catch (e) {
      _logger.severe('Error parsing near clubs: $e');
      return [];
    }
  }
}
