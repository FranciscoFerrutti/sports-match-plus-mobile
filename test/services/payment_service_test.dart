import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/services/payment_service.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

import '../helpers/test_helpers.dart';

class MockSecureStore extends Mock implements SecureStore {}

void main() {
  late PaymentService paymentService;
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
    paymentService = PaymentService(
      httpClient: mockHttpClient,
      secureStore: mockSecureStore,
    );
    when(() => mockSecureStore.getToken()).thenAnswer((_) async => 'token');
  });

  group('PaymentService', () {
    group('createPayment', () {
      test('should return Uri when payment creation is successful', () async {
        const reservationId = 'reservation-123';
        const initPoint = 'https://payment.example.com/checkout?token=abc123';

        when(() => mockHttpClient.post(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer((invocation) async {
          final uri = invocation.positionalArguments.first as Uri;
          expect(uri.toString(), equals('https://test-api.com/payments'));
          final headers = invocation.namedArguments[#headers] as Map<String, String>;
          expect(headers['C-api-key'], equals('token'));
          expect(jsonDecode(invocation.namedArguments[#body] as String),
              equals({'reservationId': reservationId}));
          return createJsonResponse({'init_point': initPoint});
        });

        final result = await paymentService.createPayment(reservationId);
        expect(result, equals(Uri.parse(initPoint)));
      });

      test('should return null when token is missing', () async {
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await paymentService.createPayment('reservation');
        expect(result, isNull);
        verifyNever(() => mockHttpClient.post(any(),
            headers: any(named: 'headers'), body: any(named: 'body')));
      });

      test('should return null when response status is not 200', () async {
        when(() => mockHttpClient.post(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createErrorResponse('error', statusCode: 500),
        );

        final result = await paymentService.createPayment('reservation');
        expect(result, isNull);
      });

      test('should return null when init_point is missing in response', () async {
        when(() => mockHttpClient.post(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createJsonResponse({}),
        );

        final result = await paymentService.createPayment('reservation');
        expect(result, isNull);
      });

      test('should return null when JSON parsing fails', () async {
        when(() => mockHttpClient.post(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createSuccessResponse('not-json'),
        );

        final result = await paymentService.createPayment('reservation');
        expect(result, isNull);
      });

      test('should handle invalid URI format', () async {
        when(() => mockHttpClient.post(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createJsonResponse({'init_point': 'invalid://'}),
        );

        final result = await paymentService.createPayment('reservation');
        expect(result, isNull);
      });

      test('should handle network errors gracefully', () async {
        when(() => mockHttpClient.post(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenThrow(Exception('network'));

        final result = await paymentService.createPayment('reservation');
        expect(result, isNull);
      });

      test('should handle 401 unauthorized error', () async {
        when(() => mockHttpClient.post(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createErrorResponse('unauthorized', statusCode: 401),
        );

        final result = await paymentService.createPayment('reservation');
        expect(result, isNull);
      });

      test('should handle 404 not found error', () async {
        when(() => mockHttpClient.post(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createErrorResponse('not found', statusCode: 404),
        );

        final result = await paymentService.createPayment('invalid-id');
        expect(result, isNull);
      });
    });
  });
}
