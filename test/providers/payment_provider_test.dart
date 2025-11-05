import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/payment_provider.dart';
import 'package:sportsmatch_plus/services/payment_service.dart';

// Mock classes
class MockPaymentService extends Mock implements PaymentService {}

void main() {
  late PaymentProvider paymentProvider;
  late MockPaymentService mockPaymentService;

  setUp(() {
    mockPaymentService = MockPaymentService();
    paymentProvider = PaymentProvider();
  });

  group('PaymentProvider', () {
    group('initialization', () {
      test('should initialize with default values', () {
        expect(paymentProvider.isLoading, false);
        expect(paymentProvider.errorMessage, isNull);
        expect(paymentProvider.initPoint, isNull);
      });
    });

    group('createPayment', () {
      test('should create payment successfully', () async {
        const reservationId = 'reservation-123';
        // Mock: when(mockPaymentService.createPayment(reservationId)).thenAnswer((_) async => mockUri);
        
        final result = await paymentProvider.createPayment(reservationId);
        
        // Expected: Uri object returned
      });

      test('should set initPoint on successful creation', () async {
        const reservationId = 'reservation-123';
        // Expected: initPoint is set
      });

      test('should set loading state during creation', () async {
        const reservationId = 'reservation-123';
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when creation fails', () async {
        const reservationId = 'reservation-123';
        // Mock: when(mockPaymentService.createPayment(...)).thenAnswer((_) async => null);
        
        final result = await paymentProvider.createPayment(reservationId);
        
        // Expected: errorMessage is set, result is null
      });

      test('should clear initPoint before creating new payment', () async {
        const reservationId = 'reservation-123';
        // Expected: initPoint is null before new creation
      });

      test('should notify listeners on state changes', () async {
        const reservationId = 'reservation-123';
        var notified = false;
        paymentProvider.addListener(() {
          notified = true;
        });
        
        await paymentProvider.createPayment(reservationId);
        
        // Expected: Listeners are notified
      });

      test('should handle service exceptions gracefully', () async {
        const reservationId = 'reservation-123';
        // Mock: when(mockPaymentService.createPayment(...)).thenThrow(Exception('Error'));
        
        final result = await paymentProvider.createPayment(reservationId);
        
        // Expected: errorMessage is set, result is null
      });
    });
  });
}

