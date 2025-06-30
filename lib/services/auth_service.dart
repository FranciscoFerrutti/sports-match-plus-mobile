import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sportsmatch_plus/services/user_service.dart';
import 'package:sportsmatch_plus/models/user.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';

class AuthService {
  final Logger _logger = Logger('AuthService');
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final UserService _userService = UserService();

  String _getBasicToken(String email, String password) {
    final credentials = '$email:$password';
    return base64Encode(utf8.encode(credentials));
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('${dotenv.env['API_URL']}/auth');

    try {
      final response = await http.get(
        url,
        headers: {
          'c-basic-auth': _getBasicToken(email, password),
        },
      );

      if (response.statusCode == 204) {
        return {
          'success': false,
          'error': 'USER_DATA_MISSING',
        };
      }

      final token = response.headers['c-api-key'];
      final body = jsonDecode(response.body);

      if (response.statusCode >= 400 || token == null) {
        return {
          'success': false,
          'error': body['message'] ?? 'EMAIL_NOT_FOUND',
        };
      }

      final user = User.fromJson(body['user']);
      _userService.updateUser(
        name: user.name,
        email: user.email,
        phone: user.phone,
        country: user.country,
        birthDate: user.birthDate,
        sports: user.sports,
        locations: user.locations,
        profileImageUrl: user.profileImageUrl,
      );

      return {
        'success': true,
        'token': token,
        'user': user,
      };
    } catch (error) {
      return {
        'success': false,
        'error': 'NETWORK_ERROR',
      };
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final url = Uri.parse('${dotenv.env['API_URL']}/auth');
    _logger.info('Registering user with data: $data');
    _logger.info('API URL: ${dotenv.env['API_URL']}');

    try {
      final response = await http.post(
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
