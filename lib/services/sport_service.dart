
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/models/sport.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

class SportService {
  static final SportService _instance = SportService._internal();
  factory SportService() => _instance;
  SportService._internal();

  final Logger _logger = Logger('SportService');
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

  Future<List<Sport>> fetchSports() async {
    final token = await _getToken();
    if (token == null) {
      _logger.severe('Token not found, cannot authenticate request');
      return [];
    }

    final url = Uri.parse('$_apiUrl/sports');
    final response = await http.get(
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
  }

}

