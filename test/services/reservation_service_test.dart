import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/models/reservation.dart';
import 'package:sportsmatch_plus/services/reservation_service.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

import '../helpers/test_helpers.dart';

class MockSecureStore extends Mock implements SecureStore {}

void main() {
  late ReservationService reservationService;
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
    reservationService = ReservationService(
      httpClient: mockHttpClient,
      secureStore: mockSecureStore,
    );
    when(() => mockSecureStore.getToken()).thenAnswer((_) async => 'token');
  });

  group('ReservationService', () {
    group('createReservation', () {
      test('should return true when reservation creation is successful', () async {
        const eventId = 1;
        const fieldId = 1;
        const slotIds = [1, 2, 3];

        when(() => mockHttpClient.send(any())).thenAnswer((invocation) async {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.method, equals('POST'));
          expect(request.url.toString(), equals('https://test-api.com/reservations/event/$eventId'));
          expect(jsonDecode(request.body), equals({'fieldId': fieldId, 'slotIds': slotIds}));
          return _response({}, statusCode: 201);
        });

        final result = await reservationService.createReservation(
          eventId: eventId,
          fieldId: fieldId,
          slotIds: slotIds,
        );
        expect(result, isTrue);
      });

      test('should return false when token is missing', () async {
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await reservationService.createReservation(
          eventId: 1,
          fieldId: 1,
          slotIds: const [1],
        );

        expect(result, isFalse);
        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should return false when response status is not 2xx', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response({}, statusCode: 400),
        );

        final result = await reservationService.createReservation(
          eventId: 1,
          fieldId: 1,
          slotIds: const [1],
        );
        expect(result, isFalse);
      });

      test('should handle empty slotIds list', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response({}, statusCode: 400),
        );

        final result = await reservationService.createReservation(
          eventId: 1,
          fieldId: 1,
          slotIds: const [],
        );
        expect(result, isFalse);
      });

      test('should handle network errors gracefully', () async {
        when(() => mockHttpClient.send(any())).thenThrow(Exception('network'));

        final result = await reservationService.createReservation(
          eventId: 1,
          fieldId: 1,
          slotIds: const [1],
        );
        expect(result, isFalse);
      });

      test('should handle 409 conflict error (duplicate reservation)', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response({}, statusCode: 409),
        );

        final result = await reservationService.createReservation(
          eventId: 1,
          fieldId: 1,
          slotIds: const [1],
        );
        expect(result, isFalse);
      });
    });

    group('fetchReservationsByEvent', () {
      final reservationJson = {
        'id': 'reservation-1',
        'eventId': '1',
        'fieldId': '1',
        'status': 'pending',
        'cost': 100.0,
        'timeSlots': [],
        'field': null,
        'payment': null,
      };

      test('should return list of reservations when API call is successful', () async {
        const eventId = '1';

        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response([reservationJson], statusCode: 200),
        );

        final result = await reservationService.fetchReservationsByEvent(eventId);
        expect(result, isA<List<Reservation>>());
        expect(result, hasLength(1));
        expect(result.first.id, equals('reservation-1'));
      });

      test('should return empty list when token is missing', () async {
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await reservationService.fetchReservationsByEvent('1');
        expect(result, isEmpty);
        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should return empty list when response status is 403', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response('forbidden', statusCode: 403),
        );

        final result = await reservationService.fetchReservationsByEvent('1');
        expect(result, isEmpty);
      });

      test('should return empty list when response status is 404', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response('not found', statusCode: 404),
        );

        final result = await reservationService.fetchReservationsByEvent('1');
        expect(result, isEmpty);
      });

      test('should return empty list when response status is not 2xx', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response('error', statusCode: 500),
        );

        final result = await reservationService.fetchReservationsByEvent('1');
        expect(result, isEmpty);
      });

      test('should return empty list when response is not a list', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response({'data': reservationJson}),
        );

        final result = await reservationService.fetchReservationsByEvent('1');
        expect(result, isEmpty);
      });

      test('should return empty list when JSON parsing fails', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response('invalid-json'),
        );

        final result = await reservationService.fetchReservationsByEvent('1');
        expect(result, isEmpty);
      });

      test('should handle empty reservations list', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response([]),
        );

        final result = await reservationService.fetchReservationsByEvent('1');
        expect(result, isEmpty);
      });
    });

    group('cancelReservation', () {
      test('should return true when cancellation is successful (204)', () async {
        const reservationId = 'reservation-123';

        when(() => mockHttpClient.send(any())).thenAnswer((invocation) async {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.method, equals('DELETE'));
          expect(request.headers['X-Auth-Type'], equals('user'));
          return _response('', statusCode: 204);
        });

        final result = await reservationService.cancelReservation(reservationId);
        expect(result, isTrue);
      });

      test('should return false when token is missing', () async {
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await reservationService.cancelReservation('reservation-123');
        expect(result, isFalse);
        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should return false when response status is not 204', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response('', statusCode: 200),
        );

        final result = await reservationService.cancelReservation('reservation-123');
        expect(result, isFalse);
      });

      test('should handle 404 not found error', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response('', statusCode: 404),
        );

        final result = await reservationService.cancelReservation('invalid-id');
        expect(result, isFalse);
      });

      test('should handle 403 forbidden error', () async {
        when(() => mockHttpClient.send(any())).thenAnswer(
          (_) => _response('', statusCode: 403),
        );

        final result = await reservationService.cancelReservation('reservation-123');
        expect(result, isFalse);
      });

      test('should handle network errors gracefully', () async {
        when(() => mockHttpClient.send(any())).thenThrow(Exception('network'));

        final result = await reservationService.cancelReservation('reservation-123');
        expect(result, isFalse);
      });

      test('should include X-Auth-Type header', () async {
        when(() => mockHttpClient.send(any())).thenAnswer((invocation) async {
          final request = invocation.positionalArguments.first as http.Request;
          expect(request.headers['X-Auth-Type'], equals('user'));
          return _response('', statusCode: 204);
        });

        await reservationService.cancelReservation('reservation-123');
      });
    });
  });
}
