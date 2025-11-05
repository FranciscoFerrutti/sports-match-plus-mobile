import 'dart:async';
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
  late MockHttpClient mockHttpClient;

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    registerHttpFallbacks();
  });

  setUp(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    mockHttpClient = MockHttpClient();
    fieldService = FieldService(httpClient: mockHttpClient);
  });

  Map<String, dynamic> createFieldJson(int id) {
    return {
      'id': id,
      'name': 'Field $id',
      'cost': 100.0 * id,
      'capacity': 10,
      'club_id': 1,
      'slot_duration': 60,
      'created_at': '2023-01-01T00:00:00Z',
      'updated_at': '2023-01-01T00:00:00Z',
    };
  }

  Map<String, dynamic> createAvailabilityJson({
    required int id,
    required int fieldId,
    String slotStatus = 'available',
  }) {
    return {
      'id': id,
      'field_id': fieldId,
      'availability_date': '2023-12-01',
      'start_time': '10:00',
      'end_time': '11:00',
      'slot_status': slotStatus,
      'created_at': '2023-01-01T00:00:00Z',
      'updated_at': '2023-01-01T00:00:00Z',
    };
  }

  void stubFieldsAndAvailability({
    required List<Map<String, dynamic>> fields,
    int fieldsStatus = 200,
    Map<int, List<Map<String, dynamic>>> availability = const {},
    Map<int, int> availabilityStatus = const {},
    Map<int, String> availabilityRaw = const {},
    Map<int, Exception> availabilityErrors = const {},
  }) {
    when(() => mockHttpClient.get(
      any(),
      headers: any(named: 'headers'),
    )).thenAnswer((invocation) async {
      final uri = invocation.positionalArguments.first as Uri;
      if (uri.path == '/fields') {
        if (fieldsStatus >= 400) {
          return createErrorResponse('error', statusCode: fieldsStatus);
        }
        return createJsonListResponse(fields);
      }

      final availabilityMatch = RegExp(r'^/fields/(\d+)/availability').firstMatch(uri.path);
      if (availabilityMatch != null) {
        final fieldId = int.parse(availabilityMatch.group(1)!);

        if (availabilityErrors.containsKey(fieldId)) {
          throw availabilityErrors[fieldId]!;
        }

        final status = availabilityStatus[fieldId] ?? 200;
        if (status >= 400) {
          return createErrorResponse('error', statusCode: status);
        }

        if (availabilityRaw.containsKey(fieldId)) {
          return createSuccessResponse(availabilityRaw[fieldId]!, statusCode: status);
        }

        final slots = availability[fieldId] ?? [];
        return createJsonListResponse(slots, statusCode: status);
      }

      final fieldMatch = RegExp(r'^/fields/(\d+)$').firstMatch(uri.path);
      if (fieldMatch != null) {
        final fieldId = int.parse(fieldMatch.group(1)!);
        final field = fields.firstWhere(
          (element) => element['id'] == fieldId,
          orElse: () => {},
        );

        if (field.isEmpty || fieldsStatus >= 400) {
          return createErrorResponse('not found', statusCode: fieldsStatus == 200 ? 404 : fieldsStatus);
        }

        return createJsonResponse(field as Map<String, dynamic>);
      }

      return createErrorResponse('not handled', statusCode: 404);
    });
  }

  group('FieldService', () {
    group('getAvailableFields', () {
      test('should return list of available fields when API call is successful', () async {
        const date = '2023-12-01';
        const time = '10:00';
        final fieldsJson = [
          createFieldJson(1),
          createFieldJson(2),
        ];
        final availability = {
          1: [createAvailabilityJson(id: 1, fieldId: 1, slotStatus: 'available')],
          2: [createAvailabilityJson(id: 2, fieldId: 2, slotStatus: 'unavailable')],
        };

        stubFieldsAndAvailability(
          fields: fieldsJson,
          availability: availability,
        );

        final result = await fieldService.getAvailableFields(
          date: date,
          time: time,
        );

        expect(result, hasLength(1));
        expect(result.first.id, equals(1));
      });

      test('should filter fields by location when provided', () async {
        const date = '2023-12-01';
        const time = '10:00';
        const location = 'Palermo';
        final fieldsJson = [createFieldJson(1)];
        final availability = {
          1: [createAvailabilityJson(id: 1, fieldId: 1)],
        };

        stubFieldsAndAvailability(
          fields: fieldsJson,
          availability: availability,
        );

        final result = await fieldService.getAvailableFields(
          date: date,
          time: time,
          location: location,
        );

        expect(result, hasLength(1));
        expect(result.first.id, equals(1));
      });

      test('should filter fields by sport when provided', () async {
        const date = '2023-12-01';
        const time = '10:00';
        const sport = 'Fútbol';
        final fieldsJson = [createFieldJson(1)];
        final availability = {
          1: [createAvailabilityJson(id: 1, fieldId: 1)],
        };

        stubFieldsAndAvailability(
          fields: fieldsJson,
          availability: availability,
        );

        final result = await fieldService.getAvailableFields(
          date: date,
          time: time,
          sport: sport,
        );

        expect(result, hasLength(1));
        expect(result.first.id, equals(1));
      });

      test('should format date correctly (1/10/2025 to 2025-10-01)', () async {
        const date = '1/10/2025';
        const time = '10:00';
        final fieldsJson = [createFieldJson(1)];
        final availability = {
          1: [createAvailabilityJson(id: 1, fieldId: 1)],
        };

        stubFieldsAndAvailability(
          fields: fieldsJson,
          availability: availability,
        );

        await fieldService.getAvailableFields(
          date: date,
          time: time,
        );

        final capturedUris = verify(() => mockHttpClient.get(
          captureAny(),
          headers: any(named: 'headers'),
        )).captured.whereType<Uri>().where((uri) => uri.path.contains('/availability'));

        expect(
          capturedUris.any((uri) => uri.query.contains('startDate=2025-10-01')),
          isTrue,
        );
      });

      test('should only include fields with at least one available slot', () async {
        const date = '2023-12-01';
        const time = '10:00';
        final fieldsJson = [
          createFieldJson(1),
          createFieldJson(2),
        ];
        final availability = {
          1: [createAvailabilityJson(id: 1, fieldId: 1, slotStatus: 'unavailable')],
          2: [createAvailabilityJson(id: 2, fieldId: 2, slotStatus: 'available')],
        };

        stubFieldsAndAvailability(
          fields: fieldsJson,
          availability: availability,
        );

        final result = await fieldService.getAvailableFields(
          date: date,
          time: time,
        );

        expect(result, hasLength(1));
        expect(result.first.id, equals(2));
      });

      test('should throw exception when API URL is not configured', () async {
        const date = '2023-12-01';
        const time = '10:00';
        dotenv.testLoad(fileInput: '');

        expect(
          fieldService.getAvailableFields(date: date, time: time),
          throwsException,
        );

        dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
      });

      test('should throw exception when fields fetch fails', () async {
        const date = '2023-12-01';
        const time = '10:00';
        stubFieldsAndAvailability(
          fields: [],
          fieldsStatus: 500,
        );

        expect(
          fieldService.getAvailableFields(date: date, time: time),
          throwsException,
        );
      });

      test('should handle timeout when fetching availability', () async {
        const date = '2023-12-01';
        const time = '10:00';
        final fieldsJson = [
          createFieldJson(1),
          createFieldJson(2),
        ];

        stubFieldsAndAvailability(
          fields: fieldsJson,
          availability: {
            2: [createAvailabilityJson(id: 2, fieldId: 2)],
          },
          availabilityErrors: {
            1: TimeoutException('timeout'),
          },
        );

        final result = await fieldService.getAvailableFields(date: date, time: time);

        expect(result, hasLength(1));
        expect(result.first.id, equals(2));
      });

      test('should skip fields when availability fetch fails', () async {
        const date = '2023-12-01';
        const time = '10:00';
        final fieldsJson = [
          createFieldJson(1),
          createFieldJson(2),
        ];

        stubFieldsAndAvailability(
          fields: fieldsJson,
          availability: {
            2: [createAvailabilityJson(id: 2, fieldId: 2)],
          },
          availabilityStatus: {
            1: 500,
          },
        );

        final result = await fieldService.getAvailableFields(date: date, time: time);

        expect(result, hasLength(1));
        expect(result.first.id, equals(2));
      });

      test('should handle malformed availability response', () async {
        const date = '2023-12-01';
        const time = '10:00';
        final fieldsJson = [
          createFieldJson(1),
          createFieldJson(2),
        ];

        stubFieldsAndAvailability(
          fields: fieldsJson,
          availability: {
            2: [createAvailabilityJson(id: 2, fieldId: 2)],
          },
          availabilityRaw: {
            1: '{}',
          },
        );

        final result = await fieldService.getAvailableFields(date: date, time: time);

        expect(result, hasLength(1));
        expect(result.first.id, equals(2));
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

        stubFieldsAndAvailability(
          fields: [fieldJson],
        );

        final result = await fieldService.getField(fieldId);

        expect(result, isA<Field>());
        expect(result.id, equals(fieldId));
      });

      test('should throw exception when response status is not 200', () async {
        const fieldId = 1;
        stubFieldsAndAvailability(
          fields: [createFieldJson(fieldId)],
          fieldsStatus: 404,
        );

        expect(
          fieldService.getField(fieldId),
          throwsException,
        );
      });

      test('should throw FormatException when JSON parsing fails', () async {
        const fieldId = 1;
        when(() => mockHttpClient.get(
          any(),
          headers: any(named: 'headers'),
        )).thenAnswer((invocation) async {
          final uri = invocation.positionalArguments.first as Uri;
          if (uri.path == '/fields/$fieldId') {
            return createJsonResponse({
              'id': fieldId,
              'name': 'Field',
              'cost': 'invalid',
            });
          }
          return createErrorResponse('error', statusCode: 404);
        });

        expect(
          fieldService.getField(fieldId),
          throwsException,
        );
      });

      test('should throw exception when field data is missing required fields', () async {
        const fieldId = 1;
        when(() => mockHttpClient.get(
          any(),
          headers: any(named: 'headers'),
        )).thenAnswer((invocation) async {
          final uri = invocation.positionalArguments.first as Uri;
          if (uri.path == '/fields/$fieldId') {
            return createJsonResponse({
              'id': fieldId,
              'cost': 100,
            });
          }
          return createErrorResponse('error', statusCode: 404);
        });

        expect(
          fieldService.getField(fieldId),
          throwsException,
        );
      });

      test('should handle network errors', () async {
        const fieldId = 1;
        when(() => mockHttpClient.get(
          any(),
          headers: any(named: 'headers'),
        )).thenThrow(Exception('network'));

        expect(
          fieldService.getField(fieldId),
          throwsException,
        );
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

        stubFieldsAndAvailability(
          fields: [],
          availability: {
            fieldId: availabilityJson,
          },
        );

        final result = await fieldService.fetchAvailabilityForField(
          fieldId: fieldId,
          date: date,
        );

        expect(result, hasLength(1));
        expect(result.first.fieldId, equals(fieldId));
      });

      test('should format date correctly', () async {
        const fieldId = 1;
        const date = '1/10/2025';

        stubFieldsAndAvailability(
          fields: [],
          availability: {
            fieldId: [createAvailabilityJson(id: 1, fieldId: fieldId)],
          },
        );

        await fieldService.fetchAvailabilityForField(
          fieldId: fieldId,
          date: date,
        );

        final availabilityUri = verify(() => mockHttpClient.get(
          captureAny(),
          headers: any(named: 'headers'),
        )).captured.whereType<Uri>().firstWhere(
          (uri) => uri.path.contains('/fields/$fieldId/availability'),
        );

        expect(
          availabilityUri.query.contains('startDate=2025-10-01'),
          isTrue,
        );
      });

      test('should throw exception when API URL is not configured', () async {
        const fieldId = 1;
        const date = '2023-12-01';
        dotenv.testLoad(fileInput: '');

        expect(
          fieldService.fetchAvailabilityForField(fieldId: fieldId, date: date),
          throwsException,
        );

        dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
      });

      test('should throw exception when response status is 400 or higher', () async {
        const fieldId = 1;
        const date = '2023-12-01';
        stubFieldsAndAvailability(
          fields: [],
          availabilityStatus: {
            fieldId: 500,
          },
        );

        expect(
          fieldService.fetchAvailabilityForField(fieldId: fieldId, date: date),
          throwsException,
        );
      });

      test('should throw exception when timeout occurs', () async {
        const fieldId = 1;
        const date = '2023-12-01';
        stubFieldsAndAvailability(
          fields: [],
          availabilityErrors: {
            fieldId: TimeoutException('timeout'),
          },
        );

        expect(
          fieldService.fetchAvailabilityForField(fieldId: fieldId, date: date),
          throwsException,
        );
      });

      test('should handle empty availability list', () async {
        const fieldId = 1;
        const date = '2023-12-01';
        stubFieldsAndAvailability(
          fields: [],
          availability: {
            fieldId: [],
          },
        );

        final result = await fieldService.fetchAvailabilityForField(
          fieldId: fieldId,
          date: date,
        );

        expect(result, isEmpty);
      });
    });
  });
}

