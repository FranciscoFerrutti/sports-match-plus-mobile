import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/event_list_provider.dart';
import 'package:sportsmatch_plus/services/event_service.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/constants/event_status.dart';

// Mock classes
class MockEventService extends Mock implements EventService {}

void main() {
  late EventListProvider eventListProvider;
  late MockEventService mockEventService;

  setUp(() {
    mockEventService = MockEventService();
    eventListProvider = EventListProvider(eventService: mockEventService);
  });

  group('EventListProvider', () {
    group('initialization', () {
      test('should initialize with default values', () {
        expect(eventListProvider.isLoading, false);
        expect(eventListProvider.errorMessage, isNull);
        expect(eventListProvider.events, isEmpty);
      });
    });

    group('loadEvents', () {
      test('should load events successfully', () async {
        final mockEvents = [
          Event(
            id: 1,
            description: 'Event 1',
            sportId: 1,
            duration: 90,
            schedule: DateTime.now(),
            location: 'Palermo',
            expertise: 1,
            remaining: 5,
            organizerType: OrganizerType.USER,
            status: EventStatus.RECRUITING.value,
          ),
        ];
        
        when(() => mockEventService.fetchEvents(queryString: null))
            .thenAnswer((_) async => mockEvents);
        
        await eventListProvider.loadEvents();
        
        expect(eventListProvider.events, mockEvents);
        expect(eventListProvider.isLoading, false);
      });

      test('should handle queryString parameter', () async {
        const queryString = 'location=Palermo';
        
        when(() => mockEventService.fetchEvents(queryString: queryString))
            .thenAnswer((_) async => <Event>[]);
        
        await eventListProvider.loadEvents(queryString: queryString);
        
        verify(() => mockEventService.fetchEvents(queryString: queryString)).called(1);
      });
    });

    group('loadNearEventsPaginated', () {
      test('should load near events with pagination', () async {
        const userId = '1';
        const page = 0;
        const limit = 10;
        
        when(() => mockEventService.fetchNearEvents(
          userId,
          queryString: '',
          page: page,
          limit: limit,
        )).thenAnswer((_) async => <Event>[]);
        
        final result = await eventListProvider.loadNearEventsPaginated(
          userId,
          page: page,
          limit: limit,
        );
        
        expect(result['events'], isA<List<Event>>());
        expect(result['hasMore'], isA<bool>());
        expect(result['page'], page);
        expect(result['limit'], limit);
      });
    });
  });
}
