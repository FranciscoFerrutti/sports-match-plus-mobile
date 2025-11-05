import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/event_provider.dart';
import 'package:sportsmatch_plus/services/event_service.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/constants/event_status.dart';

// Mock classes
class MockEventService extends Mock implements EventService {}

void main() {
  late EventProvider eventProvider;
  late MockEventService mockEventService;

  setUp(() {
    mockEventService = MockEventService();
    eventProvider = EventProvider(eventService: mockEventService);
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
        final mockEvent = Event(
          id: 1,
          description: 'Test Event',
          sportId: 1,
          duration: 90,
          schedule: DateTime.now(),
          location: 'Palermo',
          expertise: 1,
          remaining: 5,
          organizerType: OrganizerType.USER,
          status: EventStatus.RECRUITING.value,
        );
        
        when(() => mockEventService.fetchEventById(eventId))
            .thenAnswer((_) async => mockEvent);
        
        await eventProvider.loadEvent(eventId);
        
        expect(eventProvider.event, mockEvent);
        expect(eventProvider.isLoading, false);
        expect(eventProvider.errorMessage, isNull);
      });

      test('should set loading state during load', () async {
        const eventId = '1';
        final mockEvent = Event(
          id: 1,
          description: 'Test',
          sportId: 1,
          duration: 90,
          schedule: DateTime.now(),
          location: 'Palermo',
          expertise: 1,
          remaining: 5,
          organizerType: OrganizerType.USER,
          status: EventStatus.RECRUITING.value,
        );
        
        when(() => mockEventService.fetchEventById(eventId))
            .thenAnswer((_) async => Future.delayed(
              const Duration(milliseconds: 100),
              () => mockEvent,
            ));
        
        final future = eventProvider.loadEvent(eventId);
        expect(eventProvider.isLoading, true);
        
        await future;
        expect(eventProvider.isLoading, false);
      });

      test('should set error message when load fails', () async {
        const eventId = '1';
        
        when(() => mockEventService.fetchEventById(eventId))
            .thenThrow(Exception('Error'));
        
        await eventProvider.loadEvent(eventId);
        
        expect(eventProvider.errorMessage, 'Error cargando el evento');
        expect(eventProvider.event, isNull);
      });

      test('should clear event before loading', () async {
        const eventId = '1';
        final mockEvent = Event(
          id: 1,
          description: 'Test',
          sportId: 1,
          duration: 90,
          schedule: DateTime.now(),
          location: 'Palermo',
          expertise: 1,
          remaining: 5,
          organizerType: OrganizerType.USER,
          status: EventStatus.RECRUITING.value,
        );
        
        when(() => mockEventService.fetchEventById(eventId))
            .thenAnswer((_) async => Future.delayed(
              const Duration(milliseconds: 50),
              () => mockEvent,
            ));
        
        final future = eventProvider.loadEvent(eventId);
        // Event should be null initially
        expect(eventProvider.event, isNull);
        
        await future;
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
        final createdEventData = {
          ...eventData,
          'id': 1,
        };
        
        when(() => mockEventService.createEvent(eventData))
            .thenAnswer((_) async => createdEventData);
        
        final result = await eventProvider.createEvent(eventData);
        
        expect(result, createdEventData);
        expect(eventProvider.isLoading, false);
      });

      test('should rethrow exception when creation fails', () async {
        final eventData = {'description': 'Test'};
        
        when(() => mockEventService.createEvent(eventData))
            .thenThrow(Exception('Error'));
        
        expect(() => eventProvider.createEvent(eventData), throwsException);
        expect(eventProvider.errorMessage, 'Error creando el evento');
      });
    });

    group('updateEvent', () {
      test('should update event successfully', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        
        when(() => mockEventService.updateEvent(
          eventId: eventId,
          schedule: schedule,
          description: null,
          duration: null,
        )).thenAnswer((_) async => true);
        
        // Set up event to reload
        eventProvider.loadEvent('1');
        await Future.delayed(const Duration(milliseconds: 50));
        
        final result = await eventProvider.updateEvent(
          eventId: eventId,
          schedule: schedule,
        );
        
        expect(result, true);
        expect(eventProvider.isLoading, false);
      });

      test('should set error message when update fails', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        
        when(() => mockEventService.updateEvent(
          eventId: eventId,
          schedule: schedule,
          description: null,
          duration: null,
        )).thenAnswer((_) async => false);
        
        final result = await eventProvider.updateEvent(
          eventId: eventId,
          schedule: schedule,
        );
        
        expect(result, false);
        expect(eventProvider.errorMessage, contains('Error actualizando evento'));
      });
    });
  });
}
