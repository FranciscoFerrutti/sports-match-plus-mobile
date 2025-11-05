import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/models/sport.dart';
import 'package:sportsmatch_plus/services/sport_service.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

import '../helpers/test_helpers.dart';

class MockSecureStore extends Mock implements SecureStore {}

void main() {
  late SportService sportService;
  late MockHttpClient mockHttpClient;
  late MockSecureStore mockSecureStore;

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    registerHttpFallbacks();
  });

  setUp(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    mockHttpClient = MockHttpClient();
    mockSecureStore = MockSecureStore();
    sportService = SportService(
      httpClient: mockHttpClient,
      secureStore: mockSecureStore,
    );
    when(() => mockSecureStore.getToken()).thenAnswer((_) async => 'token');
  });

  group('SportService', () {
    group('fetchSports', () {
      test('should return empty list when token is null', () async {
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await sportService.fetchSports();

        expect(result, isEmpty);
        verifyNever(() => mockHttpClient.get(any(), headers: any(named: 'headers')));
      });

      test('should return empty list when token is empty', () async {
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => '');

        final result = await sportService.fetchSports();

        expect(result, isEmpty);
        verifyNever(() => mockHttpClient.get(any(), headers: any(named: 'headers')));
      });

      test('should return list of sports when API call is successful', () async {
        final sportsJson = [
          {'id': 1, 'name': 'Fútbol'},
          {'id': 2, 'name': 'Básquet'},
        ];

        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenAnswer((invocation) async {
          final uri = invocation.positionalArguments.first as Uri;
          expect(uri.toString(), equals('https://test-api.com/sports'));
          final headers = invocation.namedArguments[#headers] as Map<String, String>;
          expect(headers['C-api-key'], equals('token'));
          return createJsonListResponse(sportsJson);
        });

        final result = await sportService.fetchSports();
        expect(result, isA<List<Sport>>());
        expect(result, hasLength(2));
        expect(result.first.name, equals('Fútbol'));
      });

      test('should return empty list when response status is not 200', () async {
        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenAnswer(
          (_) async => createErrorResponse('error', statusCode: 500),
        );

        final result = await sportService.fetchSports();
        expect(result, isEmpty);
      });

      test('should return empty list when JSON parsing fails', () async {
        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenAnswer(
          (_) async => createSuccessResponse('not-json'),
        );

        final result = await sportService.fetchSports();
        expect(result, isEmpty);
      });

      test('should return empty list when response body is not a list', () async {
        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenAnswer(
          (_) async => createJsonResponse({'data': []}),
        );

        final result = await sportService.fetchSports();
        expect(result, isEmpty);
      });

      test('should handle sports with missing required fields gracefully', () async {
        final malformedJson = [
          {'id': 1},
        ];

        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenAnswer(
          (_) async => createJsonListResponse(malformedJson),
        );

        final result = await sportService.fetchSports();
        expect(result, isEmpty);
      });
    });
  });
}
