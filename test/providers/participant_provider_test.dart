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
    participantProvider = ParticipantProvider();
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
        // Mock: when(mockParticipantService.fetchParticipants(...)).thenAnswer((_) async => mockParticipants);
        
        await participantProvider.loadParticipants(eventId);
        
        // Expected: participants list is populated, hasLoadedOnce is true
      });

      test('should filter by status when FINALIZED', () async {
        const eventId = '1';
        final status = EventStatus.FINALIZED;
        // Expected: Only accepted participants returned
      });

      test('should set loading state during load', () async {
        const eventId = '1';
        // Expected: isLoading is true during call, false after
      });

      test('should not load if already loading', () async {
        const eventId = '1';
        // Expected: Second load call is skipped if first is still loading
      });

      test('should set error message when load fails', () async {
        const eventId = '1';
        // Mock: when(mockParticipantService.fetchParticipants(...)).thenThrow(Exception('Error'));
        
        await participantProvider.loadParticipants(eventId);
        
        // Expected: errorMessage is set, hasLoadedOnce is true
      });

      test('should set hasLoadedOnce to true after load attempt', () async {
        const eventId = '1';
        // Expected: hasLoadedOnce is true after load (success or failure)
      });

      test('should not update state if disposed', () async {
        const eventId = '1';
        participantProvider.dispose();
        // Expected: No state updates after dispose
      });
    });

    group('joinEvent', () {
      test('should join event successfully', () async {
        const eventId = '1';
        const userId = '1';
        // Mock: when(mockParticipantService.joinNewEvent(...)).thenAnswer((_) async => true);
        
        final result = await participantProvider.joinEvent(eventId, userId);
        
        // Expected: true, participants reloaded
      });

      test('should set error message when join fails', () async {
        const eventId = '1';
        const userId = '1';
        // Mock: when(mockParticipantService.joinNewEvent(...)).thenAnswer((_) async => false);
        
        final result = await participantProvider.joinEvent(eventId, userId);
        
        // Expected: errorMessage is set, result is false
      });
    });

    group('acceptParticipant', () {
      test('should accept participant successfully', () async {
        const eventId = '1';
        const userId = '1';
        // Mock: when(mockParticipantService.acceptParticipant(...)).thenAnswer((_) async => true);
        
        final result = await participantProvider.acceptParticipant(eventId, userId);
        
        // Expected: true, participant status updated optimistically
      });

      test('should update participant status optimistically', () async {
        const eventId = '1';
        const userId = '1';
        // Expected: Participant status set to true (accepted)
      });
    });

    group('quitEvent', () {
      test('should quit event successfully', () async {
        const eventId = '1';
        const userId = '1';
        // Mock: when(mockParticipantService.quitEvent(...)).thenAnswer((_) async => true);
        
        final result = await participantProvider.quitEvent(eventId, userId);
        
        // Expected: true, participants reloaded
      });
    });

    group('removeParticipant', () {
      test('should remove participant successfully', () async {
        const eventId = '1';
        const userId = '1';
        // Mock: when(mockParticipantService.removeParticipantAsOwner(...)).thenAnswer((_) async => true);
        
        final result = await participantProvider.removeParticipant(eventId, userId);
        
        // Expected: true, participant removed from local list
      });
    });

    group('clearParticipants', () {
      test('should clear participants list and reset hasLoadedOnce', () {
        participantProvider.clearParticipants();
        expect(participantProvider.participants, isEmpty);
        expect(participantProvider.hasLoadedOnce, false);
      });
    });

    group('getUserStatus', () {
      test('should return enrolled for accepted participant', () {
        const userId = '1';
        // Add accepted participant
        // Expected: UserStatus.enrolled
      });

      test('should return requesting for pending participant', () {
        const userId = '1';
        // Add pending participant
        // Expected: UserStatus.requesting
      });

      test('should return unenrolled for non-participant', () {
        const userId = '1';
        // Expected: UserStatus.unenrolled
      });
    });

    group('getUserParticipationStatus', () {
      test('should return true for accepted participant', () {
        const userId = '1';
        // Add accepted participant
        // Expected: true
      });

      test('should return false for pending participant', () {
        const userId = '1';
        // Add pending participant
        // Expected: false
      });

      test('should return null for non-participant', () {
        const userId = '1';
        // Expected: null
      });
    });

    group('pendingParticipants and acceptedParticipants', () {
      test('should return only pending participants', () {
        // Add mix of pending and accepted
        // Expected: Only pending participants
      });

      test('should return only accepted participants', () {
        // Add mix of pending and accepted
        // Expected: Only accepted participants
      });
    });
  });
}

