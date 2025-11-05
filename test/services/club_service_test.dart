import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/services/club_service.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';
import 'package:sportsmatch_plus/models/club.dart';
import '../helpers/test_helpers.dart';

// Mock classes
class MockSecureStore extends Mock implements SecureStore {}

void main() {
  late ClubService clubService;
  late MockSecureStore mockSecureStore;
  late MockHttpClient mockHttpClient;

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    registerHttpFallbacks();
  });

  setUp(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    mockSecureStore = MockSecureStore();
    mockHttpClient = MockHttpClient();
    clubService = ClubService(
      httpClient: mockHttpClient,
      secureStore: mockSecureStore,
    );

    when(() => mockSecureStore.getToken()).thenAnswer((_) async => 'token');
  });

  group('ClubService', () {
    group('fetchClubById', () {
      test('should return Club when API call is successful', () async {
        // Test successful club fetch
        const clubId = 1;
        final clubJson = {
          'id': clubId,
          'name': 'Test Club',
          'phone_number': '1234567890',
          'email': 'club@example.com',
          'description': 'Test description',
          'created_at': '2023-01-01T00:00:00Z',
          'updated_at': '2023-01-01T00:00:00Z',
          'fields': [],
          'events': [],
        };

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => createStreamedResponse(jsonEncode(clubJson)),
        );

        final result = await clubService.fetchClubById(clubId);

        expect(result, isNotNull);
        expect(result, isA<Club>());
        expect(result!.id, clubId);
        expect(result.name, equals('Test Club'));

        final request = verify(() => mockHttpClient.send(captureAny())).captured.single as http.Request;
        expect(request.method, equals('GET'));
        expect(request.url, Uri.parse('https://test-api.com/clubs?clubId=$clubId'));
        expect(request.headers['C-api-key'], equals('token'));
      });

      test('should return null when token is missing', () async {
        const clubId = 1;
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await clubService.fetchClubById(clubId);

        expect(result, isNull);
        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should return null when response status is 400 or higher', () async {
        const clubId = 1;

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => createStreamedResponse(
            jsonEncode({'error': 'not found'}),
            statusCode: 404,
          ),
        );

        final result = await clubService.fetchClubById(clubId);

        expect(result, isNull);
      });

      test('should return null when JSON parsing fails', () async {
        const clubId = 1;

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => createStreamedResponse('invalid-json'),
        );

        final result = await clubService.fetchClubById(clubId);

        expect(result, isNull);
      });

      test('should return null when club data is missing required fields', () async {
        const clubId = 1;
        final clubJson = {
          'id': clubId,
          'name': 'Test Club',
          'email': 'club@example.com',
          'created_at': '2023-01-01T00:00:00Z',
          'updated_at': '2023-01-01T00:00:00Z',
        };

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => createStreamedResponse(jsonEncode(clubJson)),
        );

        final result = await clubService.fetchClubById(clubId);

        expect(result, isNull);
      });

      test('should handle network errors gracefully', () async {
        const clubId = 1;

        when(() => mockHttpClient.send(any())).thenThrow(Exception('network error'));

        final result = await clubService.fetchClubById(clubId);

        expect(result, isNull);
      });
    });

    group('fetchClubs', () {
      test('should return list of clubs when API call is successful', () async {
        final clubsJson = [
          {
            'id': 1,
            'name': 'Club 1',
            'phone_number': '1234567890',
            'email': 'club1@example.com',
            'created_at': '2023-01-01T00:00:00Z',
            'updated_at': '2023-01-01T00:00:00Z',
            'fields': [],
            'events': [],
          },
          {
            'id': 2,
            'name': 'Club 2',
            'phone_number': '0987654321',
            'email': 'club2@example.com',
            'created_at': '2023-01-02T00:00:00Z',
            'updated_at': '2023-01-02T00:00:00Z',
            'fields': [],
            'events': [],
          },
        ];

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => createStreamedResponse(jsonEncode(clubsJson)),
        );

        final result = await clubService.fetchClubs();

        expect(result, hasLength(2));
        expect(result.first.name, equals('Club 1'));
        expect(result.last.name, equals('Club 2'));
      });

      test('should return empty list when token is missing', () async {
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await clubService.fetchClubs();

        expect(result, isEmpty);
        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should return empty list when response status is 400 or higher', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => createStreamedResponse('[]', statusCode: 500),
        );

        final result = await clubService.fetchClubs();

        expect(result, isEmpty);
      });

      test('should return empty list when JSON parsing fails', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => createStreamedResponse('invalid-json'),
        );

        final result = await clubService.fetchClubs();

        expect(result, isEmpty);
      });

      test('should return empty list when response is not a list', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => createStreamedResponse(jsonEncode({'items': 'not-a-list'})),
        );

        final result = await clubService.fetchClubs();

        expect(result, isEmpty);
      });

      test('should handle empty response gracefully', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => createStreamedResponse(jsonEncode([])),
        );

        final result = await clubService.fetchClubs();

        expect(result, isEmpty);
      });
    });

    group('fetchNearClubs', () {
      test('should return list of clubs when API call is successful', () async {
        const location = 'Palermo';
        final clubsJson = [
          {
            'id': 1,
            'name': 'Nearby Club',
            'phone_number': '1234567890',
            'email': 'nearby@example.com',
            'created_at': '2023-01-01T00:00:00Z',
            'updated_at': '2023-01-01T00:00:00Z',
            'fields': [],
            'events': [],
          },
        ];

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => createStreamedResponse(jsonEncode(clubsJson)),
        );

        final result = await clubService.fetchNearClubs(location);

        expect(result, hasLength(1));
        expect(result.first.name, equals('Nearby Club'));
      });

      test('should include radius parameter when provided', () async {
        const location = 'Palermo';
        const radius = 5;

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => createStreamedResponse(jsonEncode([])),
        );

        await clubService.fetchNearClubs(location, radius: radius);

        final request = verify(() => mockHttpClient.send(captureAny())).captured.single as http.Request;
        expect(request.url.queryParameters['location'], equals(location));
        expect(request.url.queryParameters['radius'], equals(radius.toString()));
      });

      test('should return empty list when token is missing', () async {
        const location = 'Palermo';
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await clubService.fetchNearClubs(location);

        expect(result, isEmpty);
        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should return empty list when response status is 400 or higher', () async {
        const location = 'Palermo';
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => createStreamedResponse('[]', statusCode: 400),
        );

        final result = await clubService.fetchNearClubs(location);

        expect(result, isEmpty);
      });

      test('should return empty list when JSON parsing fails', () async {
        const location = 'Palermo';
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => createStreamedResponse('invalid-json'),
        );

        final result = await clubService.fetchNearClubs(location);

        expect(result, isEmpty);
      });

      test('should handle network errors gracefully', () async {
        const location = 'Palermo';
        when(() => mockHttpClient.send(any())).thenThrow(Exception('network error'));

        final result = await clubService.fetchNearClubs(location);

        expect(result, isEmpty);
      });
    });
  });
}

