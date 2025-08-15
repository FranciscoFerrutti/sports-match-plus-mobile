import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

class UserService {
  final Logger _logger = Logger('UserService');
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  final String? _apiUrl = dotenv.env[EnvKeys.API_URL_KEY];
  final SecureStore _secureStore = SecureStore();

  Future<Map<String, dynamic>> fetchUserProfile(String userId) async {
    try {
      final token = await _secureStore.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.get(
        Uri.parse('$_apiUrl/users/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'c-api-key': token,
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('HTTP error! status: ${response.statusCode}');
      }
    } catch (error) {
      _logger.severe('Failed to fetch user profile: $error');
      rethrow;
    }
  }

  Future<bool> updateUser(String userId, Map<String, dynamic> userData) async {
    try {
      final token = await _secureStore.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.put(
        Uri.parse('$_apiUrl/users/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'c-api-key': token,
        },
        body: jsonEncode(userData),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        final errorBody = response.body.isNotEmpty ? jsonDecode(response.body) : {};
        throw Exception('Failed to update user: ${response.statusCode} - $errorBody');
      }
    } catch (error) {
      _logger.severe('Failed to update user: $error');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateUserImage(String userId, String base64Img) async {
    try {
      final token = await _secureStore.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Step 1: Get presigned URL
      final urlResponse = await http.put(
        Uri.parse('$_apiUrl/users/$userId/image'),
        headers: {
          'Content-Type': 'application/json',
          'c-api-key': token,
        },
      );

      if (urlResponse.statusCode != 200) {
        return {
          'status': urlResponse.statusCode,
          'message': 'Failed to upload user image',
        };
      }

      final presignedUrl = jsonDecode(urlResponse.body);

      // Step 2: Upload image to presigned URL
      final bytes = base64Decode(base64Img);
      final uploadResponse = await http.put(
        Uri.parse(presignedUrl),
        body: bytes,
        headers: {
          'Content-Type': '',
        },
      );

      return {
        'status': uploadResponse.statusCode,
        'message': uploadResponse.statusCode == 200
            ? 'Image update successful'
            : 'Failed to upload user image',
      };
    } catch (error) {
      _logger.severe('Failed to upload user image: $error');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updatePhoneNumber(String userId, String phoneNumber) async {
    try {
      final token = await _secureStore.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.put(
        Uri.parse('$_apiUrl/users/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'c-api-key': token,
        },
        body: jsonEncode({'phoneNumber': phoneNumber}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('HTTP error! status: ${response.statusCode}');
      }
    } catch (error) {
      _logger.severe('Failed to update phone number: $error');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> fetchUserImage(String userId) async {
    try {
      final token = await _secureStore.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Step 1: Get presigned URL
      final urlResponse = await http.get(
        Uri.parse('$_apiUrl/users/$userId/image'),
        headers: {
          'Content-Type': 'application/json',
          'c-api-key': token,
        },
      );

      if (urlResponse.statusCode != 200) {
        return {
          'status': urlResponse.statusCode,
          'message': 'Failed to fetch user image',
        };
      }

      final presignedUrl = jsonDecode(urlResponse.body);

      // Step 2: Fetch image from presigned URL
      final imageResponse = await http.get(Uri.parse(presignedUrl));

      if (imageResponse.statusCode == 200) {
        final base64Image = base64Encode(imageResponse.bodyBytes);
        return {
          'status': imageResponse.statusCode,
          'imageUrl': base64Image.isNotEmpty ? 'data:image/png;base64,$base64Image' : null,
        };
      }

      return {
        'status': imageResponse.statusCode,
        'message': 'Failed to fetch user image',
      };
    } catch (error) {
      _logger.severe('Failed to fetch user image: $error');
      rethrow;
    }
  }

  // Deportes disponibles
  static const List<String> availableSports = [
    'Fútbol',
    'Básquet',
    'Tenis',
    'Pádel',
    'Vóley',
    'Rugby',
    'Hockey',
    'Handball',
  ];

  // Ubicaciones disponibles
  static const List<String> availableLocations = [
    'Flores',
    'Saavedra',
    'Palermo',
    'Belgrano',
    'Villa Crespo',
    'San Telmo',
    'La Boca',
    'Recoleta',
    'Barracas',
    'Caballito',
  ];

  // Países disponibles
  static const List<String> availableCountries = [
    'Argentina',
    'Brasil',
    'Chile',
    'Uruguay',
    'Paraguay',
    'Bolivia',
    'Perú',
    'Colombia',
    'Venezuela',
    'Ecuador',
  ];
}