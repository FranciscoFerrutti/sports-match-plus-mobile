import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/models/court_availability.dart';

class FieldService {
  final Logger _logger = Logger('FieldService');
  static final FieldService _instance = FieldService._internal();
  factory FieldService() => _instance;
  FieldService._internal();

  final String? _apiUrl = dotenv.env[EnvKeys.API_URL_KEY];

  // 🔧 Función para convertir fecha al formato correcto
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

  Future<List<Field>> getAvailableFields({
    required String date,
    required String time,
    String? location,
    String? sport,
  }) async {

    if (_apiUrl == null) {
      throw Exception('API URL no configurada en .env');
    }

    try {
      // Fetch all fields
      _logger.info('📡 Fetching all fields...');
      final fieldsRes = await http.get(
        Uri.parse('$_apiUrl/fields'),
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      _logger.info('📊 Fields response status: ${fieldsRes.statusCode}');

      if (fieldsRes.statusCode >= 400) {
        throw Exception('Error fetching fields: ${fieldsRes.statusCode} - ${fieldsRes.body}');
      }

      final fieldsJson = jsonDecode(fieldsRes.body) as List;
      _logger.info('🏟️ Found ${fieldsJson.length} total fields');

      final fields = fieldsJson.map((e) {
        try {
          return Field.fromJson(e);
        } catch (parseError) {
          _logger.severe('error parsing field: $e');
          _logger.severe('parse error: $parseError');
          rethrow;
        }
      }).toList();

      List<Field> availableFields = [];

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
          final availabilityUrl = '$_apiUrl/fields/${field.id}/availability?$query';
          _logger.info('🔗 Availability URL: $availabilityUrl');

          final availRes = await http.get(
            Uri.parse(availabilityUrl),
            headers: {
              'Content-Type': 'application/json',
            },
          ).timeout(const Duration(seconds: 5));

          if (availRes.statusCode >= 400) {
            continue;
          }

          // En el método getAvailableFields, después de obtener la respuesta:

          _logger.info('📄 Availability response: ${availRes.body}');
          final slotsJson = jsonDecode(availRes.body) as List;

      // 🔧 Agregar debugging para cada slot
          for (var slotData in slotsJson) {
            _logger.info('🔍 Processing slot: $slotData');
          }

          final slots = slotsJson.map((e) {
            try {
              return CourtAvailability.fromJson(e);
            } catch (parseError) {
              _logger.info('error parsing slot: $e');
              _logger.info('parse error: $parseError');
              rethrow;
            }
          }).toList();

          final hasAvailableSlot = slots.any((slot) => slot.isAvailable);

          if (hasAvailableSlot) {
            availableFields.add(field);
          }


        } catch (fieldError) {

          // Continue with next field instead of failing completely
          continue;
        }
      }

      _logger.info('available fields count: ${availableFields.length}');
      return availableFields;

    } catch (e) {
      _logger.info(' Fatal error in getAvailableFields: $e');
      rethrow;
    }
  }

  Future<Field> getField(int fieldId) async {
    try {
      final response = await http.get(
        Uri.parse('$_apiUrl/fields/$fieldId'),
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


}