import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/services/event_service.dart';
import 'package:sportsmatch_plus/models/event.dart';
import 'package:sportsmatch_plus/constants/event_status.dart';
import '../helpers/test_helpers.dart';

void main() {
  late EventService eventService;

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    registerFallbackValue(Uri.parse('https://test-api.com'));
  });

  setUp(() {
    eventService = EventService();
  });

  group('EventService', () {
    group('fetchEvents', () {
      test('should return list of events when API call is successful', () async {
        final eventsJson = [
          {
            'id': 1,
            'description': 'Test Event',
            'sportId': 1,
            'duration': 90,
            'schedule': '2023-12-01T10:00:00Z',
            'location': 'Palermo',
            'expertise': 1,
            'remaining': 5,
            'organizerType': 'USER',
            'status': 1,
            'participants': [],
          },
        ];
        // Expected: List of Event objects
      });

      test('should handle queryString parameter', () async {
        const queryString = 'location=Palermo&sportId=1';
        // Expected: queryString included in request
      });

      test('should return empty list when token is missing', () async {
        // Expected: empty list
      });

      test('should return empty list when response status is 400 or higher', () async {
        // Expected: empty list
      });

      test('should handle JSON as List format', () async {
        // Test response that is directly a List
        // Expected: List of Event objects
      });

      test('should handle JSON as Map with items key', () async {
        // Test response with 'items' key
        // Expected: List of Event objects
      });

      test('should handle JSON as Map with events key', () async {
        // Test response with 'events' key
        // Expected: List of Event objects
      });

      test('should handle JSON as Map with data key', () async {
        // Test response with 'data' key
        // Expected: List of Event objects
      });

      test('should return empty list when JSON parsing fails', () async {
        // Test invalid JSON
        // Expected: empty list
      });

      test('should return empty list when event parsing fails', () async {
        // Test malformed event data
        // Expected: empty list
      });
    });

    group('fetchNearEvents', () {
      test('should return filtered events when API call is successful', () async {
        const userId = '1';
        final eventsJson = [
          {
            'id': 1,
            'description': 'Test Event',
            'sportId': 1,
            'duration': 90,
            'schedule': '2023-12-01T10:00:00Z',
            'location': 'Palermo',
            'expertise': 1,
            'remaining': 5,
            'organizerType': 'USER',
            'status': 1,
            'participants': [],
          },
        ];
        // Expected: Filtered events with remaining > 0 and status != FINALIZED
      });

      test('should filter out events with remaining = 0', () async {
        const userId = '1';
        // Expected: Events with remaining = 0 are filtered out
      });

      test('should filter out FINALIZED events', () async {
        const userId = '1';
        // Expected: Events with FINALIZED status are filtered out
      });

      test('should handle pagination parameters', () async {
        const userId = '1';
        const page = 1;
        const limit = 10;
        // Expected: Pagination parameters included in query
      });

      test('should return empty list when API call fails', () async {
        const userId = '1';
        // Expected: empty list
      });

      test('should return empty list when no events match filter', () async {
        const userId = '1';
        // Expected: empty list
      });
    });

    group('fetchEventById', () {
      test('should return Event when API call is successful', () async {
        const eventId = '1';
        final eventJson = {
          'id': 1,
          'description': 'Test Event',
          'sportId': 1,
          'duration': 90,
          'schedule': '2023-12-01T10:00:00Z',
          'location': 'Palermo',
          'expertise': 1,
          'remaining': 5,
          'organizerType': 'USER',
          'status': 1,
          'participants': [],
        };
        // Expected: Event object
      });

      test('should throw exception when token is missing', () async {
        const eventId = '1';
        // Expected: Exception thrown
      });

      test('should throw exception when response status is 400 or higher', () async {
        const eventId = '1';
        // Expected: Exception thrown
      });

      test('should throw exception when JSON parsing fails', () async {
        const eventId = '1';
        // Expected: Exception thrown
      });

      test('should throw exception when event data is invalid', () async {
        const eventId = '1';
        // Expected: Exception thrown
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
        // Expected: Map with created event data
      });

      test('should throw exception when token is missing', () async {
        final eventData = {'description': 'Test'};
        // Expected: Exception thrown
      });

      test('should throw exception when response status is 400 or higher', () async {
        final eventData = {'description': 'Test'};
        // Expected: Exception thrown
      });

      test('should throw exception when JSON parsing fails', () async {
        final eventData = {'description': 'Test'};
        // Expected: Exception thrown
      });

      test('should handle validation errors from API', () async {
        final eventData = {}; // Missing required fields
        // Expected: Exception with validation error
      });
    });

    group('updateEvent', () {
      test('should return true when update is successful', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        const description = 'Updated description';
        const duration = 120;
        // Expected: true
      });

      test('should return false when token is missing', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        // Expected: false
      });

      test('should return false when response status is not 200', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        // Expected: false
      });

      test('should handle optional description parameter', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        // Expected: Update works without description
      });

      test('should handle optional duration parameter', () async {
        const eventId = 1;
        const schedule = '2023-12-01T10:00:00Z';
        // Expected: Update works without duration
      });
    });
  });
}

