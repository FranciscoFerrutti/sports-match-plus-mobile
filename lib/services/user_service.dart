import 'dart:convert';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';
import 'package:mime/mime.dart';

/// Service for user-related operations: profile, image upload/fetch, update,
/// phone updates, and rating. Uses presigned S3 URLs for images.
class UserService {
  final Logger _logger = Logger('UserService');
  static final UserService _instance = UserService._internal();
  factory UserService({http.Client? httpClient, SecureStore? secureStore}) {
    if (httpClient != null) {
      _instance._httpClient = httpClient;
    }
    if (secureStore != null) {
      _instance._secureStore = secureStore;
    }
    return _instance;
  }
  UserService._internal()
      : _httpClient = http.Client(),
        _secureStore = SecureStore();

  String? get _apiUrl => dotenv.env[EnvKeys.API_URL_KEY];
  SecureStore _secureStore;
  http.Client _httpClient;

  /// Uploads a user profile image using a backend-issued presigned URL.
  /// Returns true on success, throws on configuration/network errors.
  Future<bool> uploadUserImage(String userId, File imageFile) async {
    try {
      final token = await _secureStore.getToken();
      if (token == null) throw Exception('No authentication token found');

      // Detectar MIME (image/jpeg, image/png, etc)
      final mimeType = lookupMimeType(imageFile.path) ?? 'image/jpeg';

      // Paso 1: pedir presigned URL al backend
      final apiUrl = _apiUrl;
      if (apiUrl == null) {
        throw Exception('API_URL no configurada');
      }

      final urlResponse = await _httpClient.put(
        Uri.parse('$apiUrl/users/$userId/image'),
        headers: {
          'Content-Type': mimeType,
          'c-api-key': token,
        },
      );

      if (urlResponse.statusCode != 200) {
        throw Exception('Failed to get presigned URL: ${urlResponse.statusCode}');
      }

      final body = jsonDecode(urlResponse.body);
      final presignedUrl = body['presignedPutUrl'] as String?;
      if (presignedUrl == null) {
        throw Exception('presignedPutUrl missing in response');
      }

      // Paso 2: subir la imagen directamente a S3
      final bytes = await imageFile.readAsBytes();
      final uploadResponse = await _httpClient.put(
        Uri.parse(presignedUrl),
        body: bytes,
        headers: {'Content-Type': mimeType},
      );

      if (uploadResponse.statusCode == 200) {
        _logger.info('User image uploaded successfully');
        return true;
      } else {
        _logger.severe('Upload failed: ${uploadResponse.statusCode}');
        return false;
      }
    } catch (error, stack) {
      _logger.severe('Failed to upload user image: $error\n$stack');
      rethrow;
    }
  }

  /// Fetches a user's profile JSON for [userId]. Throws on error.
  Future<Map<String, dynamic>> fetchUserProfile(String userId) async {
    try {
      final token = await _secureStore.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final apiUrl = _apiUrl;
      if (apiUrl == null) {
        throw Exception('API_URL no configurada');
      }

      final response = await _httpClient.get(
        Uri.parse('$apiUrl/users/$userId'),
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

  /// Updates the user's profile with [userData]. Returns true on success.
  /// Throws with details when the backend returns an error response.
  Future<bool> updateUser(String userId, Map<String, dynamic> userData) async {
    try {
      final token = await _secureStore.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final apiUrl = _apiUrl;
      if (apiUrl == null) {
        throw Exception('API_URL no configurada');
      }

      final response = await _httpClient.put(
        Uri.parse('$apiUrl/users/$userId'),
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

  /// Updates the user's phone number and returns the updated payload.
  Future<Map<String, dynamic>> updatePhoneNumber(String userId, String phoneNumber) async {
    try {
      final token = await _secureStore.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final apiUrl = _apiUrl;
      if (apiUrl == null) {
        throw Exception('API_URL no configurada');
      }

      final response = await _httpClient.put(
        Uri.parse('$apiUrl/users/$userId'),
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

  /// Fetches the user's image using a presigned GET URL and returns base64 data.
  Future<String?> fetchUserImage(String userId) async {
    try {
      final token = await _secureStore.getToken();
      if (token == null) throw Exception('No authentication token found');

      // Paso 1: pedir presigned GET URL al backend
      final apiUrl = _apiUrl;
      if (apiUrl == null) {
        throw Exception('API_URL no configurada');
      }

      final urlResponse = await _httpClient.get(
        Uri.parse('$apiUrl/users/$userId/image'),
        headers: {
          'Content-Type': 'application/json',
          'c-api-key': token,
        },
      );

      if (urlResponse.statusCode != 200) {
        _logger.warning('Failed to get presigned GET URL: ${urlResponse.statusCode}');
        return null;
      }

      final body = jsonDecode(urlResponse.body);
      final presignedUrl = body['presignedGetUrl'] as String?;
      if (presignedUrl == null) throw Exception('presignedGetUrl missing in response');

      // Paso 2: descargar la imagen desde S3
      final imageResponse = await _httpClient.get(Uri.parse(presignedUrl));
      if (imageResponse.statusCode == 200) {
        final base64Image = base64Encode(imageResponse.bodyBytes);
        return base64Image;
      } else {
        _logger.warning('Image fetch failed: ${imageResponse.statusCode}');
        return null;
      }
    } catch (error, stack) {
      _logger.severe('Failed to fetch user image: $error\n$stack');
      rethrow;
    }
  }

  /// Submits a rating for [participantId] in [eventId] with a [rating]. Returns true on success.
  Future<bool> rateUser(String eventId, double rating, String participantId) async {
    try {
      _logger.info('RATING USER: $participantId WITH RATING: $rating FOR EVENT: $eventId');
      
      final token = await _secureStore.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final apiUrl = _apiUrl;
      if (apiUrl == null) {
        throw Exception('API_URL no configurada');
      }

      final response = await _httpClient.post(
        Uri.parse('$apiUrl/users/$participantId/rating'),
        headers: {
          'Content-Type': 'application/json',
          'c-api-key': token,
        },
        body: jsonEncode({
          'eventId': eventId,
          'rating': rating,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _logger.info('User rating submitted successfully');
        return true;
      } else {
        throw Exception('HTTP error! status: ${response.statusCode}');
      }
    } catch (error) {
      _logger.severe('Failed to rate user: $error');
      rethrow;
    }
  }

  // Deportes disponibles
  /// Local list of available sports for UI fallbacks/mocks.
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
  /// Local list of available locations for UI fallbacks/mocks.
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
  /// Local list of available countries for UI fallbacks/mocks.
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
