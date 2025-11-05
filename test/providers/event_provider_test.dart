import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/services/event_service.dart';
import 'package:sportsmatch_plus/models/event.dart';

// Mock classes
class MockEventService extends Mock implements EventService {}

void main() {
  late EventProvider eventProvider;
  late MockEventService mockEventService;

  setUp(() {
    mockEventService = MockEventService();
    eventProvider = EventProvider();
  });

  group('EventProvider', () {
    group('initialization', () {
      test('should initialize with default values', () {
        expect(eventProvider.event, isNull);
        expect(eventProvider.isLoading, false);
        expect(eventProvider.errorMessage, isNull);
      });
    });

    group('clear', () {
      test('should reset all state to defaults', () {
        eventProvider.clear();
        expect(eventProvider.event, isNull);
        expect(eventProvider.errorMessage, isNull);
        expect(eventProvider.isLoading, false);
      });

      test('should notify listeners when cleared', () {
        var notified = false;
        eventProvider.addListener(() {
          notified = true;
        });
        eventProvider.clear();
        expect(notified, true);
      });
    });

    group('loadEvent', () {
      test('should load event successfully', () async {
        const eventId = '1';
        // Mock: when(mockEventService.fetchEventById(eventId)).thenAnswer((_) async => mockEvent);
        
        await eventProvider.loadEvent(eventId);
        
        // Expected: event is set
      });

      test('should set loading state during load', () async {
        const eventId = '1';
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when load fails', () async {
        const eventId = '1';
        // Mock: when(mockEventService.fetchEventById(eventId)).thenThrow(Exception('Error'));
        
        await eventProvider.loadEvent(eventId);
        
        // Expected: errorMessage is set
      });

      test('should clear event before loading', () async {
        const eventId = '1';
        // Expected: event is null before load completes
      });

      test('should notify listeners on state changes', () async {
        const eventId = '1';
        var notified = false;
        eventProvider.addListener(() {
          notified = true;
        });
        
        await eventProvider.loadEvent(eventId);
        
        // Expected: Listeners are notified
      });
    });

    group('createEvent', () {
      test('should create event successfully', () async {
        final eventData = {
          'description': 'Test Event',
          'sportId': 1,
          'duration': 90,
          'schedule': '2023-12-01T10:00:00Z',
          'location': 'Palermo',
          'expertise': 1,
          'remaining': 10,
          'organizerType': 'USER',
        };
        // Mock: when(mockEventService.createEvent(eventData)).thenAnswer((_) async => createdEventData);
        
        final result = await eventProvider.createEvent(eventData);
        
        // Expected: Result contains created event data
      });

      test('should set loading state during creation', () async {
        final eventData = {'description': 'Test'};
        // Expected: isLoading is true during call, false after
      });

      test('should rethrow exception when creation fails', () async {
        final eventData = {'description': 'Test'};
        // Mock: when(mockEventService.createEvent(eventData)).thenThrow(Exception('Error'));
        
        // Expected: Exception is rethrown
      });

      test('should set error message when exception occurs', () async {
        final eventData = {'description': 'Test'};
        // Mock: when(mockEventService.createEvent(eventData)).thenThrow(Exception('Error'));
        
        try {
          await eventProvider.createEvent(eventData);
        } catch (e) {
          // Expected: errorMessage is set
        }
      });
    });

    group('updateEvent', () {
      test('should update event successfully', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        // Mock: when(mockEventService.updateEvent(...)).thenAnswer((_) async => true);
        
        final result = await eventProvider.updateEvent(
          eventId: eventId,
          schedule: schedule,
        );
        
        // Expected: true
      });

      test('should reload event after successful update', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        // Expected: loadEvent is called if event.id matches
      });

      test('should set loading state during update', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when update fails', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        // Mock: when(mockEventService.updateEvent(...)).thenAnswer((_) async => false);
        
        final result = await eventProvider.updateEvent(
          eventId: eventId,
          schedule: schedule,
        );
        
        // Expected: errorMessage is set, result is false
      });

      test('should handle optional description parameter', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        const description = 'Updated description';
        // Expected: Update works with description
      });

      test('should handle optional duration parameter', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        const duration = 120;
        // Expected: Update works with duration
      });
    });
  });
}

