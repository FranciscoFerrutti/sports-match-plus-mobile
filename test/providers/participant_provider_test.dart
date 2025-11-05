import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/participant_provider.dart';
import 'package:sportsmatch_plus/services/participant_service.dart';
import 'package:sportsmatch_plus/models/participant.dart';
import 'package:sportsmatch_plus/constants/event_status.dart';
import 'package:sportsmatch_plus/constants/user_status.dart';

// Mock classes
class MockParticipantService extends Mock implements ParticipantService {}

void main() {
  late ParticipantProvider participantProvider;
  late MockParticipantService mockParticipantService;

  setUp(() {
    mockParticipantService = MockParticipantService();
    participantProvider = ParticipantProvider(
      participantService: mockParticipantService,
    );
  });

  group('ParticipantProvider', () {
    group('initialization', () {
      test('should initialize with default values', () {
        expect(participantProvider.isLoading, false);
        expect(participantProvider.errorMessage, isNull);
        expect(participantProvider.participants, isEmpty);
        expect(participantProvider.hasLoadedOnce, false);
      });
    });

    group('loadParticipants', () {
      test('should load participants successfully', () async {
        const eventId = '1';
        final mockParticipants = [
          Participant(
            id: 1,
            userId: 1,
            eventId: 1,
            status: true,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        ];
        
        when(() => mockParticipantService.fetchParticipants(eventId))
            .thenAnswer((_) async => mockParticipants);
        
        await participantProvider.loadParticipants(eventId);
        
        expect(participantProvider.participants, mockParticipants);
        expect(participantProvider.hasLoadedOnce, true);
        expect(participantProvider.isLoading, false);
      });

      test('should not load if already loading', () async {
        const eventId = '1';
        
        when(() => mockParticipantService.fetchParticipants(eventId))
            .thenAnswer((_) async => Future.delayed(
              const Duration(milliseconds: 200),
              () => <Participant>[],
            ));
        
        // Start first load
        participantProvider.loadParticipants(eventId);
        
        // Try to load again while first is loading
        await participantProvider.loadParticipants(eventId);
        
        // Should only be called once
        verify(() => mockParticipantService.fetchParticipants(eventId)).called(1);
      });

      test('should set error message when load fails', () async {
        const eventId = '1';
        
        when(() => mockParticipantService.fetchParticipants(eventId))
            .thenThrow(Exception('Error'));
        
        await participantProvider.loadParticipants(eventId);
        
        expect(participantProvider.errorMessage, 'Error cargando participantes');
        expect(participantProvider.participants, isEmpty);
        expect(participantProvider.hasLoadedOnce, true);
      });
    });

    group('joinEvent', () {
      test('should join event successfully', () async {
        const eventId = '1';
        const userId = '1';
        
        when(() => mockParticipantService.joinNewEvent(eventId, userId))
            .thenAnswer((_) async => true);
        when(() => mockParticipantService.fetchParticipants(eventId))
            .thenAnswer((_) async => <Participant>[]);
        
        final result = await participantProvider.joinEvent(eventId, userId);
        
        expect(result, true);
        verify(() => mockParticipantService.joinNewEvent(eventId, userId)).called(1);
      });

      test('should set error message when join fails', () async {
        const eventId = '1';
        const userId = '1';
        
        when(() => mockParticipantService.joinNewEvent(eventId, userId))
            .thenAnswer((_) async => false);
        
        final result = await participantProvider.joinEvent(eventId, userId);
        
        expect(result, false);
        expect(participantProvider.errorMessage, 'Error al anotarse al evento');
      });
    });

    group('acceptParticipant', () {
      test('should accept participant successfully', () async {
        const eventId = '1';
        const userId = '1';
        
        // Add a pending participant first
        participantProvider.upsertLocalParticipant(
          eventId: eventId,
          userId: userId,
          status: false,
        );
        
        when(() => mockParticipantService.acceptParticipant(eventId, userId))
            .thenAnswer((_) async => true);
        
        final result = await participantProvider.acceptParticipant(eventId, userId);
        
        expect(result, true);
        final participant = participantProvider.participants.firstWhere(
          (p) => p.userId.toString() == userId,
        );
        expect(participant.status, true);
      });
    });

    group('getUserStatus', () {
      test('should return enrolled for accepted participant', () {
        const userId = '1';
        
        participantProvider.upsertLocalParticipant(
          eventId: '1',
          userId: userId,
          status: true,
        );
        
        expect(participantProvider.getUserStatus(userId), UserStatus.enrolled);
      });

      test('should return requesting for pending participant', () {
        const userId = '1';
        
        participantProvider.upsertLocalParticipant(
          eventId: '1',
          userId: userId,
          status: false,
        );
        
        expect(participantProvider.getUserStatus(userId), UserStatus.requesting);
      });

      test('should return unenrolled for non-participant', () {
        const userId = '999';
        expect(participantProvider.getUserStatus(userId), UserStatus.unenrolled);
      });
    });

    group('clearParticipants', () {
      test('should clear participants list and reset hasLoadedOnce', () {
        participantProvider.upsertLocalParticipant(
          eventId: '1',
          userId: '1',
          status: true,
        );
        
        participantProvider.clearParticipants();
        
        expect(participantProvider.participants, isEmpty);
        expect(participantProvider.hasLoadedOnce, false);
      });
    });
  });
}
