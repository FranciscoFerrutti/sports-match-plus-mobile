import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/reservation_provider.dart';
import 'package:sportsmatch_plus/services/reservation_service.dart';
import 'package:sportsmatch_plus/models/reservation.dart';
import 'package:sportsmatch_plus/constants/reservation_status.dart';

// Mock classes
class MockReservationService extends Mock implements ReservationService {}

void main() {
  late ReservationProvider reservationProvider;
  late MockReservationService mockReservationService;

  setUp(() {
    mockReservationService = MockReservationService();
    reservationProvider = ReservationProvider(
      reservationService: mockReservationService,
    );
  });

  group('ReservationProvider', () {
    group('initialization', () {
      test('should initialize with default values', () {
        expect(reservationProvider.isLoading, false);
        expect(reservationProvider.errorMessage, isNull);
        expect(reservationProvider.reservations, isEmpty);
      });
    });

    group('loadReservationsByEvent', () {
      test('should load reservations successfully', () async {
        const eventId = '1';
        final mockReservations = [
          Reservation(
            id: 'reservation-1',
            eventId: eventId,
            fieldId: '1',
            status: ReservationStatus.pending,
          ),
        ];
        
        when(() => mockReservationService.fetchReservationsByEvent(eventId))
            .thenAnswer((_) async => mockReservations);
        
        await reservationProvider.loadReservationsByEvent(eventId);
        
        expect(reservationProvider.reservations, mockReservations);
        expect(reservationProvider.isLoading, false);
      });

      test('should set error message when load fails', () async {
        const eventId = '1';
        
        when(() => mockReservationService.fetchReservationsByEvent(eventId))
            .thenThrow(Exception('Error'));
        
        await reservationProvider.loadReservationsByEvent(eventId);
        
        expect(reservationProvider.errorMessage, 'Error cargando reservas');
      });
    });

    group('createReservation', () {
      test('should create reservation successfully', () async {
        const eventId = 1;
        const fieldId = 1;
        const slotIds = [1, 2, 3];
        
        when(() => mockReservationService.createReservation(
          eventId: eventId,
          fieldId: fieldId,
          slotIds: slotIds,
        )).thenAnswer((_) async => true);
        
        when(() => mockReservationService.fetchReservationsByEvent(eventId.toString()))
            .thenAnswer((_) async => <Reservation>[]);
        
        final result = await reservationProvider.createReservation(
          eventId: eventId,
          fieldId: fieldId,
          slotIds: slotIds,
        );
        
        expect(result, true);
      });
    });

    group('cancelReservation', () {
      test('should cancel reservation successfully', () async {
        const eventId = '1';
        const reservationId = 'reservation-123';
        
        when(() => mockReservationService.cancelReservation(reservationId))
            .thenAnswer((_) async => true);
        
        when(() => mockReservationService.fetchReservationsByEvent(eventId))
            .thenAnswer((_) async => <Reservation>[]);
        
        final result = await reservationProvider.cancelReservation(
          eventId: eventId,
          reservationId: reservationId,
        );
        
        expect(result, true);
      });
    });
  });
}
