import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/constants/event_status.dart';
import 'package:sportsmatch_plus/models/participant.dart';
import 'package:sportsmatch_plus/services/participant_service.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

import '../helpers/test_helpers.dart';

class MockSecureStore extends Mock implements SecureStore {}

void main() {
  late ParticipantService participantService;
  late MockHttpClient mockHttpClient;
  late MockSecureStore mockSecureStore;

  Future<http.StreamedResponse> _response(
    dynamic body, {
    int statusCode = 200,
  }) {
    final payload = body is String ? body : jsonEncode(body);
    return createStreamedResponse(payload, statusCode: statusCode);
  }

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    registerHttpFallbacks();
  });

  setUp(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    mockHttpClient = MockHttpClient();
    mockSecureStore = MockSecureStore();
    participantService = ParticipantService(
      httpClient: mockHttpClient,
      secureStore: mockSecureStore,
    );
    when(() => mockSecureStore.getToken()).thenAnswer((_) async => 'token');
  });

  group('ParticipantService', () {
    group('joinNewEvent', () {
      test('should return true when joining is successful', () async {
        const eventId = '1';
        const userId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer((invocation) async {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.method, equals('POST'));
          expect(request.url.toString(), equals('https://test-api.com/events/$eventId/participants'));
          expect(request.headers['C-api-key'], equals('token'));
          expect(
            request.headers['Content-Type'],
            startsWith('application/json'),
          );
          expect(jsonDecode(request.body), equals({'userId': userId}));
          return _response({}, statusCode: 201);
        });

        final result = await participantService.joinNewEvent(eventId, userId);
        expect(result, isTrue);
      });

      test('should return false when token is missing', () async {
        const eventId = '1';
        const userId = '1';
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await participantService.joinNewEvent(eventId, userId);

        expect(result, isFalse);
        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should return false when response status is 400 or higher', () async {
        const eventId = '1';
        const userId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response({}, statusCode: 409),
        );

        final result = await participantService.joinNewEvent(eventId, userId);
        expect(result, isFalse);
      });

      test('should handle network errors gracefully', () async {
        const eventId = '1';
        const userId = '1';

        when(() => mockHttpClient.send(any())).thenThrow(Exception('network'));

        final result = await participantService.joinNewEvent(eventId, userId);
        expect(result, isFalse);
      });

      test('should handle duplicate join requests', () async {
        const eventId = '1';
        const userId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response({'message': 'Already joined'}, statusCode: 409),
        );

        final result = await participantService.joinNewEvent(eventId, userId);
        expect(result, isFalse);
      });
    });

    group('acceptParticipant', () {
      test('should return true when acceptance is successful', () async {
        const eventId = '1';
        const userId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer((invocation) async {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.method, equals('PUT'));
          expect(request.headers['x-auth-type'], equals('user'));
          expect(jsonDecode(request.body), equals({'status': true}));
          return _response({}, statusCode: 200);
        });

        final result = await participantService.acceptParticipant(eventId, userId);
        expect(result, isTrue);
      });

      test('should return false when token is missing', () async {
        const eventId = '1';
        const userId = '1';
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await participantService.acceptParticipant(eventId, userId);
        expect(result, isFalse);
        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should return false when response status is 400 or higher', () async {
        const eventId = '1';
        const userId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response({}, statusCode: 400),
        );

        final result = await participantService.acceptParticipant(eventId, userId);
        expect(result, isFalse);
      });

      test('should include x-auth-type header', () async {
        const eventId = '1';
        const userId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer((invocation) async {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.headers['x-auth-type'], equals('user'));
          return _response({}, statusCode: 200);
        });

        await participantService.acceptParticipant(eventId, userId);
      });
    });

    group('fetchParticipants', () {
      final participantJson = {
        'id': 1,
        'userId': 1,
        'eventId': 1,
        'participantStatus': true,
        'created_at': '2023-01-01T00:00:00Z',
        'updated_at': '2023-01-01T00:00:00Z',
      };

      test('should return list of participants when API call is successful', () async {
        const eventId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response([participantJson]),
        );

        final result = await participantService.fetchParticipants(eventId);
        expect(result, isA<List<Participant>>());
        expect(result, hasLength(1));
        expect(result.first.userId, equals(1));
      });

      test('should filter by status=accepted when status is FINALIZED', () async {
        const eventId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer((invocation) async {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.url.queryParameters['status'], equals('accepted'));
          return _response([participantJson]);
        });

        await participantService.fetchParticipants(
          eventId,
          status: EventStatus.FINALIZED,
        );
      });

      test('should handle JSON as List format', () async {
        const eventId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response([participantJson]),
        );

        final result = await participantService.fetchParticipants(eventId);
        expect(result, hasLength(1));
      });

      test('should handle JSON as Map with participants key', () async {
        const eventId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response({'participants': [participantJson]}),
        );

        final result = await participantService.fetchParticipants(eventId);
        expect(result, hasLength(1));
      });

      test('should handle JSON as Map with items key', () async {
        const eventId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response({'items': [participantJson]}),
        );

        final result = await participantService.fetchParticipants(eventId);
        expect(result, hasLength(1));
      });

      test('should return empty list when token is missing', () async {
        const eventId = '1';
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await participantService.fetchParticipants(eventId);
        expect(result, isEmpty);
        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should return empty list when response status is 400 or higher', () async {
        const eventId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response([], statusCode: 500),
        );

        final result = await participantService.fetchParticipants(eventId);
        expect(result, isEmpty);
      });

      test('should return empty list when JSON parsing fails', () async {
        const eventId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response('invalid-json'),
        );

        final result = await participantService.fetchParticipants(eventId);
        expect(result, isEmpty);
      });

      test('should return empty list when unexpected JSON structure', () async {
        const eventId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response({'unexpected': 'format'}),
        );

        final result = await participantService.fetchParticipants(eventId);
        expect(result, isEmpty);
      });
    });

    group('quitEvent', () {
      test('should return true when quitting is successful', () async {
        const eventId = '1';
        const userId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer((invocation) async {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.method, equals('DELETE'));
          expect(request.headers['x-auth-type'], equals('user'));
          return _response({}, statusCode: 204);
        });

        final result = await participantService.quitEvent(eventId, userId);
        expect(result, isTrue);
      });

      test('should return false when token is missing', () async {
        const eventId = '1';
        const userId = '1';
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await participantService.quitEvent(eventId, userId);
        expect(result, isFalse);
        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should return false when response status is 400 or higher', () async {
        const eventId = '1';
        const userId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response({}, statusCode: 400),
        );

        final result = await participantService.quitEvent(eventId, userId);
        expect(result, isFalse);
      });

      test('should include x-auth-type header', () async {
        const eventId = '1';
        const userId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer((invocation) async {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.headers['x-auth-type'], equals('user'));
          return _response({}, statusCode: 204);
        });

        await participantService.quitEvent(eventId, userId);
      });
    });

    group('removeParticipantAsOwner', () {
      test('should return true when removal is successful', () async {
        const eventId = '1';
        const userId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response({}, statusCode: 200),
        );

        final result = await participantService.removeParticipantAsOwner(eventId, userId);
        expect(result, isTrue);
      });

      test('should return false when token is missing', () async {
        const eventId = '1';
        const userId = '1';
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await participantService.removeParticipantAsOwner(eventId, userId);
        expect(result, isFalse);
        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should return false when response status is 400 or higher', () async {
        const eventId = '1';
        const userId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response({}, statusCode: 400),
        );

        final result = await participantService.removeParticipantAsOwner(eventId, userId);
        expect(result, isFalse);
      });

      test('should include x-auth-type header', () async {
        const eventId = '1';
        const userId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer((invocation) async {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.headers['x-auth-type'], equals('user'));
          return _response({}, statusCode: 200);
        });

        await participantService.removeParticipantAsOwner(eventId, userId);
      });
    });
  });
}
