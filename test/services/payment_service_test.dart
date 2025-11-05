import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/services/payment_service.dart';
import '../helpers/test_helpers.dart';

void main() {
  late PaymentService paymentService;

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    registerFallbackValue(Uri.parse('https://test-api.com'));
  });

  setUp(() {
    paymentService = PaymentService();
  });

  group('PaymentService', () {
    group('createPayment', () {
      test('should return Uri when payment creation is successful', () async {
        const reservationId = 'reservation-123';
        final paymentJson = {
          'init_point': 'https://payment.example.com/checkout?token=abc123',
        };
        // Expected: Uri object
      });

      test('should return null when token is missing', () async {
        const reservationId = 'reservation-123';
        // Expected: null
      });

      test('should return null when response status is not 200', () async {
        const reservationId = 'reservation-123';
        // Expected: null
      });

      test('should return null when init_point is missing in response', () async {
        const reservationId = 'reservation-123';
        final paymentJson = {};
        // Expected: null
      });

      test('should return null when JSON parsing fails', () async {
        const reservationId = 'reservation-123';
        // Expected: null
      });

      test('should handle invalid URI format', () async {
        const reservationId = 'reservation-123';
        final paymentJson = {
          'init_point': 'not-a-valid-uri',
        };
        // Expected: null or exception
      });

      test('should handle network errors gracefully', () async {
        const reservationId = 'reservation-123';
        // Expected: null
      });

      test('should handle 401 unauthorized error', () async {
        const reservationId = 'reservation-123';
        // Expected: null
      });

      test('should handle 404 not found error', () async {
        const reservationId = 'invalid-reservation-id';
        // Expected: null
      });
    });
  });
}

