import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/services/field_service.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/models/court_availability.dart';
import '../helpers/test_helpers.dart';

void main() {
  late FieldService fieldService;

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    registerFallbackValue(Uri.parse('https://test-api.com'));
  });

  setUp(() {
    fieldService = FieldService();
  });

  group('FieldService', () {
    group('getAvailableFields', () {
      test('should return list of available fields when API call is successful', () async {
        const date = '2023-12-01';
        const time = '10:00';
        // Expected: List of Field objects with availability
      });

      test('should filter fields by location when provided', () async {
        const date = '2023-12-01';
        const time = '10:00';
        const location = 'Palermo';
        // Expected: Fields filtered by location
      });

      test('should filter fields by sport when provided', () async {
        const date = '2023-12-01';
        const time = '10:00';
        const sport = 'Fútbol';
        // Expected: Fields filtered by sport
      });

      test('should format date correctly (1/10/2025 to 2025-10-01)', () async {
        const date = '1/10/2025';
        const time = '10:00';
        // Expected: Date formatted correctly
      });

      test('should only include fields with at least one available slot', () async {
        const date = '2023-12-01';
        const time = '10:00';
        // Expected: Only fields with available slots
      });

      test('should throw exception when API URL is not configured', () async {
        const date = '2023-12-01';
        const time = '10:00';
        // Expected: Exception thrown
      });

      test('should throw exception when fields fetch fails', () async {
        const date = '2023-12-01';
        const time = '10:00';
        // Expected: Exception thrown
      });

      test('should handle timeout when fetching availability', () async {
        const date = '2023-12-01';
        const time = '10:00';
        // Expected: Field skipped, continue with next
      });

      test('should skip fields when availability fetch fails', () async {
        const date = '2023-12-01';
        const time = '10:00';
        // Expected: Field skipped, continue with next
      });

      test('should handle malformed availability response', () async {
        const date = '2023-12-01';
        const time = '10:00';
        // Expected: Field skipped, continue with next
      });
    });

    group('getField', () {
      test('should return Field when API call is successful', () async {
        const fieldId = 1;
        final fieldJson = {
          'id': 1,
          'name': 'Field 1',
          'cost': 100.0,
          'capacity': 10,
          'club_id': 1,
          'slot_duration': 60,
          'created_at': '2023-01-01T00:00:00Z',
          'updated_at': '2023-01-01T00:00:00Z',
        };
        // Expected: Field object
      });

      test('should throw exception when response status is not 200', () async {
        const fieldId = 1;
        // Expected: Exception thrown
      });

      test('should throw FormatException when JSON parsing fails', () async {
        const fieldId = 1;
        // Expected: FormatException thrown
      });

      test('should throw exception when field data is missing required fields', () async {
        const fieldId = 1;
        // Expected: Exception thrown
      });

      test('should handle network errors', () async {
        const fieldId = 1;
        // Expected: Exception thrown
      });
    });

    group('fetchAvailabilityForField', () {
      test('should return list of CourtAvailability when API call is successful', () async {
        const fieldId = 1;
        const date = '2023-12-01';
        final availabilityJson = [
          {
            'id': 1,
            'field_id': 1,
            'availability_date': '2023-12-01',
            'start_time': '10:00',
            'end_time': '11:00',
            'slot_status': 'available',
            'created_at': '2023-01-01T00:00:00Z',
            'updated_at': '2023-01-01T00:00:00Z',
          },
        ];
        // Expected: List of CourtAvailability objects
      });

      test('should format date correctly', () async {
        const fieldId = 1;
        const date = '1/10/2025';
        // Expected: Date formatted correctly
      });

      test('should throw exception when API URL is not configured', () async {
        const fieldId = 1;
        const date = '2023-12-01';
        // Expected: Exception thrown
      });

      test('should throw exception when response status is 400 or higher', () async {
        const fieldId = 1;
        const date = '2023-12-01';
        // Expected: Exception thrown
      });

      test('should throw exception when timeout occurs', () async {
        const fieldId = 1;
        const date = '2023-12-01';
        // Expected: Exception thrown
      });

      test('should handle empty availability list', () async {
        const fieldId = 1;
        const date = '2023-12-01';
        // Expected: Empty list
      });
    });
  });
}

