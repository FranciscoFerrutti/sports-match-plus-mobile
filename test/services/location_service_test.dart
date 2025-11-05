import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/services/location_service.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';
import '../helpers/test_helpers.dart';

class MockSecureStore extends Mock implements SecureStore {}

void main() {
  late LocationService locationService;
  late MockHttpClient mockHttpClient;
  late MockSecureStore mockSecureStore;

  Future<http.StreamedResponse> _successResponse(List<String> locations) {
    return createStreamedResponse(jsonEncode(locations));
  }

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    registerHttpFallbacks();
  });

  setUp(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    mockHttpClient = MockHttpClient();
    mockSecureStore = MockSecureStore();
    locationService = LocationService(
      httpClient: mockHttpClient,
      secureStore: mockSecureStore,
    );
    when(() => mockSecureStore.getToken()).thenAnswer((_) async => 'token');
  });

  group('LocationService', () {
    group('fetchLocations', () {
      test('should return list of locations when API call is successful', () async {
        const userId = '1';
        final locationsJson = ['Palermo', 'Belgrano', 'Recoleta'];

        when(() => mockHttpClient.send(any())).thenAnswer((invocation) {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.url.toString(),
              equals('https://test-api.com/locations?userId=1&filterOut=true&limit=200'));
          expect(request.headers['C-api-key'], equals('token'));
          return _successResponse(locationsJson);
        });

        final result = await locationService.fetchLocations(userId);
        expect(result, equals(locationsJson));
      });

      test('should handle queryString parameter', () async {
        const userId = '1';
        const queryString = 'filter=active';
        when(() => mockHttpClient.send(any())).thenAnswer((invocation) async {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.url.query.contains('filter=active'), isTrue);
          expect(request.url.query.contains('filterOut=true'), isTrue);
          expect(request.url.query.contains('limit=200'), isTrue);
          return await _successResponse([]);
        });

        await locationService.fetchLocations(userId, queryString: queryString);
      });

      test('should return empty list when token is missing', () async {
        const userId = '1';
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await locationService.fetchLocations(userId);

        expect(result, isEmpty);
        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should return empty list when response status is 400 or higher', () async {
        const userId = '1';
        when(() => mockHttpClient.send(any())).thenAnswer((_) async {
          return createStreamedResponse('[]', statusCode: 500);
        });

        final result = await locationService.fetchLocations(userId);
        expect(result, isEmpty);
      });

      test('should return empty list when JSON parsing fails', () async {
        const userId = '1';
        when(() => mockHttpClient.send(any())).thenAnswer((_) async {
          return createStreamedResponse('invalid-json');
        });

        final result = await locationService.fetchLocations(userId);
        expect(result, isEmpty);
      });

      test('should return empty list when response is not a list', () async {
        const userId = '1';
        when(() => mockHttpClient.send(any())).thenAnswer((_) async {
          return createStreamedResponse(jsonEncode({'data': 'not-a-list'}));
        });

        final result = await locationService.fetchLocations(userId);
        expect(result, isEmpty);
      });

      test('should handle empty response gracefully', () async {
        const userId = '1';
        when(() => mockHttpClient.send(any())).thenAnswer((_) async {
          return _successResponse([]);
        });

        final result = await locationService.fetchLocations(userId);
        expect(result, isEmpty);
      });

      test('should include filterOut=true in request', () async {
        const userId = '1';
        when(() => mockHttpClient.send(any())).thenAnswer((invocation) async {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.url.query.contains('filterOut=true'), isTrue);
          return _successResponse([]);
        });

        await locationService.fetchLocations(userId);
      });

      test('should include limit=200 in request', () async {
        const userId = '1';
        when(() => mockHttpClient.send(any())).thenAnswer((invocation) async {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.url.queryParameters['limit'], equals('200'));
          return _successResponse([]);
        });

        await locationService.fetchLocations(userId);
      });
    });
  });
}

