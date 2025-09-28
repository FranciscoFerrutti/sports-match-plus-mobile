import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/constants/env_keys.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/models/court_availability.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';
import 'package:sportsmatch_plus/models/RawField.dart';

class FieldService {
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
      print('error formatting date: $e');
      return date;
    }
  }

  Future<List<RawField>> getAvailableFields({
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
      print('📡 Fetching all fields...');
      final fieldsRes = await http.get(
        Uri.parse('$_apiUrl/fields'),
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      print('📊 Fields response status: ${fieldsRes.statusCode}');

      if (fieldsRes.statusCode >= 400) {
        throw Exception('Error fetching fields: ${fieldsRes.statusCode} - ${fieldsRes.body}');
      }

      final fieldsJson = jsonDecode(fieldsRes.body) as List;
      print('🏟️ Found ${fieldsJson.length} total fields');

      final fields = fieldsJson.map((e) {
        try {
          return RawField.fromJson(e);
        } catch (parseError) {
          print('error parsing field: $e');
          print('parse error: $parseError');
          rethrow;
        }
      }).toList();

      List<RawField> availableFields = [];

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
          print('🔗 Availability URL: $availabilityUrl');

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

          print('📄 Availability response: ${availRes.body}');
          final slotsJson = jsonDecode(availRes.body) as List;

      // 🔧 Agregar debugging para cada slot
          for (var slotData in slotsJson) {
            print('🔍 Processing slot: $slotData');
          }

          final slots = slotsJson.map((e) {
            try {
              return CourtAvailability.fromJson(e);
            } catch (parseError) {
              print('error parsing slot: $e');
              print('parse error: $parseError');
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

      print('available fields count: ${availableFields.length}');
      return availableFields;

    } catch (e) {
      print(' Fatal error in getAvailableFields: $e');
      rethrow;
    }
  }
}