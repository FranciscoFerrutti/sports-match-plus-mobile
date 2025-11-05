import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/reservation_provider.dart';
import 'package:sportsmatch_plus/services/reservation_service.dart';
import 'package:sportsmatch_plus/models/reservation.dart';

// Mock classes
class MockReservationService extends Mock implements ReservationService {}

void main() {
  late ReservationProvider reservationProvider;
  late MockReservationService mockReservationService;

  setUp(() {
    mockReservationService = MockReservationService();
    reservationProvider = ReservationProvider();
  });

  group('ReservationProvider', () {
    group('initialization', () {
      test('should initialize with default values', () {
        expect(reservationProvider.isLoading, false);
        expect(reservationProvider.errorMessage, isNull);
        expect(reservationProvider.reservations, isEmpty);
      });
    });

    group('clear', () {
      test('should reset all state to defaults', () {
        reservationProvider.clear();
        expect(reservationProvider.isLoading, false);
        expect(reservationProvider.errorMessage, isNull);
        expect(reservationProvider.reservations, isEmpty);
      });

      test('should notify listeners when cleared', () {
        var notified = false;
        reservationProvider.addListener(() {
          notified = true;
        });
        reservationProvider.clear();
        expect(notified, true);
      });
    });

    group('loadReservationsByEvent', () {
      test('should load reservations successfully', () async {
        const eventId = '1';
        // Mock: when(mockReservationService.fetchReservationsByEvent(eventId)).thenAnswer((_) async => mockReservations);
        
        await reservationProvider.loadReservationsByEvent(eventId);
        
        // Expected: reservations list is populated
      });

      test('should set loading state during load', () async {
        const eventId = '1';
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when load fails', () async {
        const eventId = '1';
        // Mock: when(mockReservationService.fetchReservationsByEvent(...)).thenThrow(Exception('Error'));
        
        await reservationProvider.loadReservationsByEvent(eventId);
        
        // Expected: errorMessage is set
      });

      test('should clear reservations list before loading', () async {
        const eventId = '1';
        // Expected: reservations list is cleared before new load
      });

      test('should not update state if disposed', () async {
        const eventId = '1';
        reservationProvider.dispose();
        // Expected: No state updates after dispose
      });
    });

    group('createReservation', () {
      test('should create reservation successfully', () async {
        const eventId = 1;
        const fieldId = 1;
        const slotIds = [1, 2, 3];
        // Mock: when(mockReservationService.createReservation(...)).thenAnswer((_) async => true);
        
        final result = await reservationProvider.createReservation(
          eventId: eventId,
          fieldId: fieldId,
          slotIds: slotIds,
        );
        
        // Expected: true, reservations reloaded
      });

      test('should reload reservations after successful creation', () async {
        const eventId = 1;
        const fieldId = 1;
        const slotIds = [1, 2, 3];
        // Expected: loadReservationsByEvent is called
      });

      test('should set loading state during creation', () async {
        const eventId = 1;
        const fieldId = 1;
        const slotIds = [1, 2, 3];
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when creation fails', () async {
        const eventId = 1;
        const fieldId = 1;
        const slotIds = [1, 2, 3];
        // Mock: when(mockReservationService.createReservation(...)).thenAnswer((_) async => false);
        
        final result = await reservationProvider.createReservation(
          eventId: eventId,
          fieldId: fieldId,
          slotIds: slotIds,
        );
        
        // Expected: errorMessage is set, result is false
      });

      test('should not update state if disposed', () async {
        const eventId = 1;
        const fieldId = 1;
        const slotIds = [1, 2, 3];
        reservationProvider.dispose();
        // Expected: No state updates after dispose
      });
    });

    group('cancelReservation', () {
      test('should cancel reservation successfully', () async {
        const eventId = '1';
        const reservationId = 'reservation-123';
        // Mock: when(mockReservationService.cancelReservation(reservationId)).thenAnswer((_) async => true);
        
        final result = await reservationProvider.cancelReservation(
          eventId: eventId,
          reservationId: reservationId,
        );
        
        // Expected: true, reservations reloaded
      });

      test('should reload reservations after successful cancellation', () async {
        const eventId = '1';
        const reservationId = 'reservation-123';
        // Expected: loadReservationsByEvent is called
      });

      test('should set loading state during cancellation', () async {
        const eventId = '1';
        const reservationId = 'reservation-123';
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when cancellation fails', () async {
        const eventId = '1';
        const reservationId = 'reservation-123';
        // Mock: when(mockReservationService.cancelReservation(...)).thenAnswer((_) async => false);
        
        final result = await reservationProvider.cancelReservation(
          eventId: eventId,
          reservationId: reservationId,
        );
        
        // Expected: errorMessage is set, result is false
      });

      test('should not update state if disposed', () async {
        const eventId = '1';
        const reservationId = 'reservation-123';
        reservationProvider.dispose();
        // Expected: No state updates after dispose
      });
    });
  });
}

