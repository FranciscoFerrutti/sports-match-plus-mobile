import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/models/user.dart';
import 'package:logging/logging.dart';

/// Handles authentication API calls such as login and registration.
///
/// Uses `http.Client` and environment `API_URL` to communicate with the backend.
/// Exposes helpers to log in (returns token and user) and register.
class AuthService {
  final Logger _logger = Logger('AuthService');
  static final AuthService _instance = AuthService._internal();
  factory AuthService({http.Client? httpClient}) {
    if (httpClient != null) {
      _instance._httpClient = httpClient;
    }
    return _instance;
  }
  AuthService._internal() : _httpClient = http.Client();

  String? get _apiUrl => dotenv.env[EnvKeys.API_URL_KEY];
  http.Client _httpClient;

  /// Builds a Basic-like token from [email] and [password] used by the backend.
  String _getBasicToken(String email, String password) {
    final credentials = '$email:$password';
    return base64Encode(utf8.encode(credentials));
  }

  /// Attempts to authenticate a user.
  ///
  /// Returns a map on success: `{ 'success': true, 'token': String, 'user': Map }`.
  /// Returns `{ 'success': false, 'error': String }` on failure.
  /// Logs relevant info and handles missing env or network errors gracefully.
  Future<Map<String, dynamic>> login(String email, String password) async {
    _logger.info('Attempting to log in with email: $email');

    final apiUrl = _apiUrl;
    if (apiUrl == null) {
      _logger.severe('API_URL not found in environment');
      return {
        'success': false,
        'error': 'ENV_NOT_INITIALIZED',
      };
    }

    final url = Uri.parse('$apiUrl/auth');
    try {
      _logger.info('API URL: $apiUrl');

      final response = await _httpClient.get(
        url,
        headers: {
          'c-basic-auth': _getBasicToken(email, password),
        },
      );

      _logger.info('Response status: ${response.statusCode}');

      if (response.statusCode == 204) {
        return {
          'success': false,
          'error': 'USER_DATA_MISSING',
        };
      }

      final token = response.headers['c-api-key'];

      // Solo intentamos parsear el body si no es 204 y hay contenido
      final body = response.body.isNotEmpty ? jsonDecode(response.body) : null;

      if (response.statusCode >= 400 || token == null) {
        return {
          'success': false,
          'error': body?['message'] ?? (token == null ? 'TOKEN_NOT_FOUND' : 'EMAIL_NOT_FOUND'),
        };
      }

      final userJson = body?['user'];
      if (userJson == null) {
        return {
          'success': false,
          'error': 'USER_DATA_MISSING',
        };
      }

      final user = User.fromJson(userJson);
      _logger.info('User data retrieved: ${user.toJson()}');

      if (!user.isComplete) {
        _logger.warning('User data is incomplete: ${user.toJson()}');
        return {
          'success': false,
          'error': 'USER_DATA_INCOMPLETE',
        };
      }

      return {
        'success': true,
        'token': token,
        'user': userJson,
      };
    } catch (error, stacktrace) {
      _logger.severe('Login failed', error, stacktrace);
      return {
        'success': false,
        'error': 'NETWORK_ERROR',
      };
    }
  }

  /// Registers a new user with the provided [data].
  ///
  /// Returns `{ 'ok': true }` on success (201 Created) or a map with
  /// `status`, optional `internalStatus`, and `message` when the request fails.
  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final apiUrl = _apiUrl;
    if (apiUrl == null) {
      _logger.severe('API_URL not found in environment for registration');
      return {
        'status': 500,
        'message': 'API_URL no configurada',
      };
    }

    final url = Uri.parse('$apiUrl/auth');
    _logger.info('Registering user with data: $data');
    _logger.info('API URL: $_apiUrl');

    try {
      final response = await _httpClient.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      _logger.info('Response status: ${response.statusCode}');
      _logger.info('Full response: ${response.body}');

      if (response.statusCode == 201) {
        return { 'ok': true };
      }

      Map<String, dynamic> json;
      try {
        json = jsonDecode(response.body);
      } catch (e) {
        return {
          'status': response.statusCode,
          'message': 'Error al parsear respuesta JSON',
        };
      }

      return {
        'status': response.statusCode,
        'internalStatus': json['internalStatus'] ?? 'UNKNOWN',
        'message': json['message'] ?? 'Error desconocido',
      };
    } catch (e) {
      _logger.severe('Error en el registro: $e');
      return {
        'status': 500,
        'message': 'Error de conexión con el servidor',
      };
    }
  }
}
