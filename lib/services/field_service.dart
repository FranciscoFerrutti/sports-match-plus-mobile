import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/models/court_availability.dart';

/// Service to retrieve fields and their availability from the backend.
class FieldService {
  final Logger _logger = Logger('FieldService');
  static final FieldService _instance = FieldService._internal();
  factory FieldService({http.Client? httpClient}) {
    if (httpClient != null) {
      _instance._httpClient = httpClient;
    }
    return _instance;
  }
  FieldService._internal() : _httpClient = http.Client();

  String? get _apiUrl => dotenv.env[EnvKeys.API_URL_KEY];
  http.Client _httpClient;

  // 🔧 Función para convertir fecha al formato correcto
  /// Normalizes human-friendly dates (e.g., 1/10/2025) to API format YYYY-MM-DD.
  String _formatDateForAPI(String date) {
    try {
      // Si viene en formato "1/10/2025", convertir a "2025-10-01"
      final parts = date.split('/');
      if (parts.length == 3) {
        final day = parts[0].padLeft(2, '0');
        final month = parts[1].padLeft(2, '0');
        final year = parts[2];
        return '$year-$month-$day';
      }
      return date; // Si ya está en formato correcto, devolverlo tal como está
    } catch (e) {
      _logger.severe('error formatting date: $e');
      return date;
    }
  }

  /// Fetches all fields and filters those with availability for the given [date].
  /// Returns only fields that have at least one available slot.
  Future<List<Field>> getAvailableFields({
    required String date,
    required String time,
    String? location,
    String? sport,
  }) async {

    final apiUrl = _apiUrl;
    if (apiUrl == null) {
      throw Exception('API URL no configurada en .env');
    }

    try {
      // Fetch all fields
      final fieldsRes = await _httpClient.get(
        Uri.parse('$apiUrl/fields'),
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));


      if (fieldsRes.statusCode >= 400) {
        throw Exception('Error fetching fields: ${fieldsRes.statusCode} - ${fieldsRes.body}');
      }

      final fieldsJson = jsonDecode(fieldsRes.body) as List;

      final fields = fieldsJson.map((e) {
        try {
          return Field.fromJson(e);
        } catch (parseError) {
          _logger.severe('error parsing field: $e');
          _logger.severe('parse error: $parseError');
          rethrow;
        }
      }).toList();

      final List<Field> availableFields = [];

      // 🔧 Formatear fecha correctamente
      final formattedDate = _formatDateForAPI(date);
      // Check availability for each field
      for (var field in fields) {
        try {


          // 🔧 Usar parámetros que coincidan con tu API
          final params = <String, String>{
            'startDate': formattedDate,
            'endDate': formattedDate,
          };

          final query = Uri(queryParameters: params).query;
          final availabilityUrl = '$apiUrl/fields/${field.id}/availability?$query';
          final availRes = await _httpClient.get(
            Uri.parse(availabilityUrl),
            headers: {
              'Content-Type': 'application/json',
            },
          ).timeout(const Duration(seconds: 5));

          if (availRes.statusCode >= 400) {
            continue;
          }

          final decoded = jsonDecode(availRes.body);
          if (decoded is! List) {
            // unexpected payload; skip this field
            continue;
          }
          final slots = decoded.map((e) {
            try {
              return CourtAvailability.fromJson(e);
            } catch (parseError) {
              _logger.info('error parsing slot: $e');
              _logger.info('parse error: $parseError');
              rethrow;
            }
          }).toList();

          // add field only if at least one slot is available
          final hasAvailable = slots.any((s) => s.isAvailable);
          if (hasAvailable) {
            availableFields.add(field);
          }


        } catch (fieldError) {

          // Continue with next field instead of failing completely
          continue;
        }
      }

      return availableFields;

    } catch (e) {
      _logger.info(' Fatal error in getAvailableFields: $e');
      rethrow;
    }
  }

  /// Retrieves a single field by [fieldId]. Throws on error.
  Future<Field> getField(int fieldId) async {
    try {
    final apiUrl = _apiUrl;
    if (apiUrl == null) {
      throw Exception('API URL no configurada en .env');
    }

    final response = await _httpClient.get(
        Uri.parse('$apiUrl/fields/$fieldId'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        return Field.fromJson(data);
      } else {
        throw Exception(
          'Error al obtener el campo $fieldId. '
              'StatusCode: ${response.statusCode}, '
              'Body: ${response.body}',
        );
      }
    } on FormatException catch (e) {
      // Error de parseo de JSON o validaciones en Field.fromJson
      throw Exception('Error de formato al parsear Field $fieldId: $e');
    } catch (e) {
      // Cualquier otro error (timeout, conexión, etc.)
      throw Exception('Error inesperado al obtener Field $fieldId: $e');
    }
  }

  // Ligera variante solo para el filtrado: obtener disponibilidad de un field en una fecha
  /// Lightweight convenience to fetch availability used in filtering UIs.
  Future<List<CourtAvailability>> getFieldAvailabilityForFiltering({
    required int fieldId,
    required String date,
  }) async {
    return fetchAvailabilityForField(fieldId: fieldId, date: date);
  }

  /// Obtiene la disponibilidad (slots) para un field y una fecha específica
  /// Fetches availability (slots) for a field on a [date].
  Future<List<CourtAvailability>> fetchAvailabilityForField({
    required int fieldId,
    required String date,
  }) async {
    final apiUrl = _apiUrl;
    if (apiUrl == null) {
      throw Exception('API URL no configurada en .env');
    }

    final formattedDate = _formatDateForAPI(date);
    final params = <String, String>{
      'startDate': formattedDate,
      'endDate': formattedDate,
    };
    final query = Uri(queryParameters: params).query;
    final availabilityUrl = '$apiUrl/fields/$fieldId/availability?$query';


    final availRes = await _httpClient.get(
      Uri.parse(availabilityUrl),
      headers: {
        'Content-Type': 'application/json',
      },
    ).timeout(const Duration(seconds: 10));

    if (availRes.statusCode >= 400) {
      throw Exception('Error obteniendo disponibilidad del field $fieldId: ${availRes.statusCode}');
    }

    final slotsJson = jsonDecode(availRes.body) as List;
    return slotsJson.map((e) => CourtAvailability.fromJson(e)).toList();
  }


}
