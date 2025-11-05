import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/services/event_service.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/constants/event_status.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';
import '../helpers/test_helpers.dart';

class MockSecureStore extends Mock implements SecureStore {}

void main() {
  late EventService eventService;
  late MockHttpClient mockHttpClient;
  late MockSecureStore mockSecureStore;

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    registerHttpFallbacks();
    registerFallbackValue(http.Request('GET', Uri.parse('https://test-api.com')));
  });

  setUp(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    mockHttpClient = MockHttpClient();
    mockSecureStore = MockSecureStore();
    eventService = EventService(httpClient: mockHttpClient, secureStore: mockSecureStore);
    when(() => mockSecureStore.getToken()).thenAnswer((_) async => 'token');
  });

  Map<String, dynamic> createEventJson({
    int id = 1,
    int remaining = 5,
    int status = 1,
    List<dynamic> participants = const [],
  }) {
    return {
      'id': id,
      'description': 'Test Event $id',
      'sportId': 1,
      'duration': 90,
      'schedule': '2023-12-01T10:00:00Z',
      'location': 'Palermo',
      'expertise': 1,
      'remaining': remaining,
      'organizerType': 'USER',
      'status': status,
      'participants': participants,
      'owner': {
        'id': '1',
        'firstName': 'John',
        'lastName': 'Doe',
        'email': 'john@example.com',
        'phoneNumber': '1234567890',
        'country': 'Argentina',
        'birthDate': '1990-01-01',
        'rating': {'rate': 4.5, 'count': 10},
        'matchesPlayed': 10,
        'sports': [1],
        'locations': ['Palermo'],
      },
    };
  }

  Future<void> stubSendResponse(
    dynamic body, {
    int statusCode = 200,
  }) async {
    final payload = body is String ? body : jsonEncode(body);
    when(() => mockHttpClient.send(any())).thenAnswer(
      (_) => createStreamedResponse(payload, statusCode: statusCode),
    );
  }

  group('EventService', () {
    group('fetchEvents', () {
      test('should return list of events when API call is successful', () async {
        final eventsJson = [
          createEventJson(),
        ];

        await stubSendResponse(eventsJson);

        final result = await eventService.fetchEvents();

        expect(result, hasLength(1));
        expect(result.first.description, equals('Test Event 1'));
      });

      test('should handle queryString parameter', () async {
        const queryString = 'location=Palermo&sportId=1';
        await stubSendResponse([]);

        await eventService.fetchEvents(queryString: queryString);

        final request = verify(() => mockHttpClient.send(captureAny())).captured.single as http.Request;
        expect(request.url.query.contains('location=Palermo'), isTrue);
        expect(request.url.query.contains('sportId=1'), isTrue);
      });

      test('should return empty list when token is missing', () async {
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);
        final result = await eventService.fetchEvents();
        expect(result, isEmpty);
        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should return empty list when response status is 400 or higher', () async {
        await stubSendResponse([], statusCode: 500);
        final result = await eventService.fetchEvents();
        expect(result, isEmpty);
      });

      test('should handle JSON as List format', () async {
        await stubSendResponse([createEventJson(id: 2)]);
        final result = await eventService.fetchEvents();
        expect(result.map((e) => e.id), contains(2));
      });

      test('should handle JSON as Map with items key', () async {
        await stubSendResponse({
          'items': [createEventJson(id: 3)],
        });
        final result = await eventService.fetchEvents();
        expect(result.map((e) => e.id), contains(3));
      });

      test('should handle JSON as Map with events key', () async {
        await stubSendResponse({
          'events': [createEventJson(id: 4)],
        });
        final result = await eventService.fetchEvents();
        expect(result.map((e) => e.id), contains(4));
      });

      test('should handle JSON as Map with data key', () async {
        await stubSendResponse({
          'data': [createEventJson(id: 5)],
        });
        final result = await eventService.fetchEvents();
        expect(result.map((e) => e.id), contains(5));
      });

      test('should return empty list when JSON parsing fails', () async {
        await stubSendResponse('invalid-json');
        final result = await eventService.fetchEvents();
        expect(result, isEmpty);
      });

      test('should return empty list when event parsing fails', () async {
        await stubSendResponse([
          {
            'id': 1,
            'description': 'Invalid event',
          }
        ]);
        final result = await eventService.fetchEvents();
        expect(result, isEmpty);
      });
    });

    group('fetchNearEvents', () {
      test('should return filtered events when API call is successful', () async {
        const userId = '1';
        final eventsJson = [
          createEventJson(id: 1, remaining: 5, status: EventStatus.RECRUITING.value),
          createEventJson(id: 2, remaining: 0, status: EventStatus.IN_PROGRESS.value),
        ];

        await stubSendResponse({'items': eventsJson});

        final result = await eventService.fetchNearEvents(userId);

        expect(result, hasLength(1));
        expect(result.first.id, equals(1));
      });

      test('should filter out events with remaining = 0', () async {
        const userId = '1';
        final eventsJson = [
          createEventJson(remaining: 0, status: EventStatus.RECRUITING.value),
        ];

        await stubSendResponse(eventsJson);

        final result = await eventService.fetchNearEvents(userId);
        expect(result, isEmpty);
      });

      test('should filter out FINALIZED events', () async {
        const userId = '1';
        final eventsJson = [
          createEventJson(status: EventStatus.FINALIZED.value, remaining: 5),
        ];

        await stubSendResponse(eventsJson);

        final result = await eventService.fetchNearEvents(userId);
        expect(result, isEmpty);
      });

      test('should handle pagination parameters', () async {
        const userId = '1';
        const page = 1;
        const limit = 10;

        await stubSendResponse([]);

        await eventService.fetchNearEvents(userId, page: page, limit: limit);

        final request = verify(() => mockHttpClient.send(captureAny())).captured.single as http.Request;
        final query = request.url.query;
        expect(query.contains('page=$page'), isTrue);
        expect(query.contains('limit=$limit'), isTrue);
        expect(query.contains('filterOut=true'), isTrue);
      });

      test('should return empty list when API call fails', () async {
        const userId = '1';
        await stubSendResponse([], statusCode: 500);
        final result = await eventService.fetchNearEvents(userId);
        expect(result, isEmpty);
      });

      test('should return empty list when no events match filter', () async {
        const userId = '1';
        final eventsJson = [
          createEventJson(remaining: 0, status: EventStatus.FINALIZED.value),
        ];

        await stubSendResponse(eventsJson);

        final result = await eventService.fetchNearEvents(userId);
        expect(result, isEmpty);
      });
    });

    group('fetchEventById', () {
      test('should return Event when API call is successful', () async {
        const eventId = '1';
        final eventJson = createEventJson(id: 10);

        await stubSendResponse(eventJson);

        final result = await eventService.fetchEventById(eventId);

        expect(result, isA<Event>());
        expect(result.id, equals(10));
      });

      test('should throw exception when token is missing', () async {
        const eventId = '1';
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        expect(
          eventService.fetchEventById(eventId),
          throwsException,
        );

        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should throw exception when response status is 400 or higher', () async {
        const eventId = '1';
        await stubSendResponse({}, statusCode: 404);

        expect(
          eventService.fetchEventById(eventId),
          throwsException,
        );
      });

      test('should throw exception when JSON parsing fails', () async {
        const eventId = '1';
        await stubSendResponse('invalid-json');

        expect(
          eventService.fetchEventById(eventId),
          throwsException,
        );
      });

      test('should throw exception when event data is invalid', () async {
        const eventId = '1';
        final invalidJson = {
          'id': 1,
          'description': 'Invalid Event',
        };

        await stubSendResponse(invalidJson);

        expect(
          eventService.fetchEventById(eventId),
          throwsException,
        );
      });
    });

    group('createEvent', () {
      test('should return created event data when API call is successful', () async {
        final eventData = {
          'description': 'New Event',
          'sportId': 1,
          'duration': 90,
          'schedule': '2023-12-01T10:00:00Z',
          'location': 'Palermo',
          'expertise': 1,
          'remaining': 10,
          'organizerType': 'USER',
        };
        final responseJson = {
          'id': 99,
          'description': 'New Event',
        };

        await stubSendResponse(responseJson);

        final result = await eventService.createEvent(eventData);

        expect(result, equals(responseJson));
      });

      test('should throw exception when token is missing', () async {
        final eventData = {'description': 'Test'};
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        expect(
          eventService.createEvent(eventData),
          throwsException,
        );

        verifyNever(() => mockHttpClient.send(any()));
      });

      test('should throw exception when response status is 400 or higher', () async {
        final eventData = {'description': 'Test'};
        await stubSendResponse({'message': 'error'}, statusCode: 400);

        expect(
          eventService.createEvent(eventData),
          throwsException,
        );
      });

      test('should throw exception when JSON parsing fails', () async {
        final eventData = {'description': 'Test'};
        await stubSendResponse('invalid-json');

        expect(
          eventService.createEvent(eventData),
          throwsException,
        );
      });

      test('should handle validation errors from API', () async {
        final eventData = {"":""}; // Missing required fields
        await stubSendResponse(
          {'message': 'Validation error'},
          statusCode: 422,
        );

        expect(
          eventService.createEvent(eventData),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('updateEvent', () {
      test('should return true when update is successful', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        const description = 'Updated description';
        const duration = 120;

        when(() => mockHttpClient.patch(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        )).thenAnswer((_) async => http.Response('', 200));

        final result = await eventService.updateEvent(
          eventId: eventId,
          schedule: schedule,
          description: description,
          duration: duration,
        );

        expect(result, isTrue);

        final captured = verify(() => mockHttpClient.patch(
          Uri.parse('https://test-api.com/events/$eventId'),
          headers: captureAny(named: 'headers'),
          body: captureAny(named: 'body'),
        )).captured;

        final headers = captured.first as Map<String, String>;
        final body = jsonDecode(captured.last as String) as Map<String, dynamic>;

        expect(headers['C-api-key'], equals('token'));
        expect(body['schedule'], equals(schedule));
        expect(body['description'], equals(description));
        expect(body['duration'], equals(duration));
      });

      test('should return false when token is missing', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        final result = await eventService.updateEvent(
          eventId: eventId,
          schedule: schedule,
        );

        expect(result, isFalse);
        verifyNever(() => mockHttpClient.patch(any(), headers: any(named: 'headers'), body: any(named: 'body')));
      });

      test('should return false when response status is not 200', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';

        when(() => mockHttpClient.patch(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        )).thenAnswer((_) async => http.Response('', 400));

        final result = await eventService.updateEvent(
          eventId: eventId,
          schedule: schedule,
        );

        expect(result, isFalse);
      });

      test('should handle optional description parameter', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';

        when(() => mockHttpClient.patch(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        )).thenAnswer((_) async => http.Response('', 200));

        final result = await eventService.updateEvent(
          eventId: eventId,
          schedule: schedule,
        );

        expect(result, isTrue);

        final body = jsonDecode(verify(() => mockHttpClient.patch(
          Uri.parse('https://test-api.com/events/$eventId'),
          headers: any(named: 'headers'),
          body: captureAny(named: 'body'),
        )).captured.single as String) as Map<String, dynamic>;

        expect(body.containsKey('description'), isFalse);
      });

      test('should handle optional duration parameter', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';

        when(() => mockHttpClient.patch(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        )).thenAnswer((_) async => http.Response('', 200));

        final result = await eventService.updateEvent(
          eventId: eventId,
          schedule: schedule,
          description: 'Desc',
        );

        expect(result, isTrue);

        final body = jsonDecode(verify(() => mockHttpClient.patch(
          Uri.parse('https://test-api.com/events/$eventId'),
          headers: any(named: 'headers'),
          body: captureAny(named: 'body'),
        )).captured.single as String) as Map<String, dynamic>;

        expect(body.containsKey('duration'), isFalse);
      });
    });
  });
}

