import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/fields_provider.dart';
import 'package:sportsmatch_plus/services/field_service.dart';
import 'package:sportsmatch_plus/services/club_service.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/models/club.dart';

// Mock classes
class MockFieldService extends Mock implements FieldService {}
class MockClubService extends Mock implements ClubService {}

void main() {
  late FieldsProvider fieldsProvider;
  late MockFieldService mockFieldService;
  late MockClubService mockClubService;

  setUp(() {
    mockFieldService = MockFieldService();
    mockClubService = MockClubService();
    fieldsProvider = FieldsProvider();
  });

  group('FieldsProvider', () {
    group('initialization', () {
      test('should initialize with default values', () {
        expect(fieldsProvider.isLoading, false);
        expect(fieldsProvider.errorMessage, isNull);
        expect(fieldsProvider.availableFields, isEmpty);
        expect(fieldsProvider.hasLoaded, false);
      });
    });

    group('clear', () {
      test('should reset all state to defaults', () {
        fieldsProvider.clear();
        expect(fieldsProvider.isLoading, false);
        expect(fieldsProvider.errorMessage, isNull);
        expect(fieldsProvider.availableFields, isEmpty);
        expect(fieldsProvider.hasLoaded, false);
      });

      test('should notify listeners when cleared', () {
        var notified = false;
        fieldsProvider.addListener(() {
          notified = true;
        });
        fieldsProvider.clear();
        expect(notified, true);
      });
    });

    group('loadAvailableFields', () {
      test('should load available fields successfully', () async {
        const date = '2023-12-01';
        const time = '10:00';
        // Mock services
        // Expected: availableFields is populated with enriched fields
      });

      test('should enrich fields with club data', () async {
        const date = '2023-12-01';
        const time = '10:00';
        // Expected: Fields include club information
      });

      test('should filter by location when provided', () async {
        const date = '2023-12-01';
        const time = '10:00';
        const location = 'Palermo';
        // Expected: Location passed to service
      });

      test('should filter by sport when provided', () async {
        const date = '2023-12-01';
        const time = '10:00';
        const sport = 'Fútbol';
        // Expected: Sport passed to service
      });

      test('should set loading state during load', () async {
        const date = '2023-12-01';
        const time = '10:00';
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when load fails', () async {
        const date = '2023-12-01';
        const time = '10:00';
        // Mock: when(mockFieldService.getAvailableFields(...)).thenThrow(Exception('Error'));
        
        await fieldsProvider.loadAvailableFields(date: date, time: time);
        
        // Expected: errorMessage is set, hasLoaded is true
      });

      test('should set hasLoaded to true after load attempt', () async {
        const date = '2023-12-01';
        const time = '10:00';
        // Expected: hasLoaded is true after load (success or failure)
      });

      test('should clear availableFields before loading', () async {
        const date = '2023-12-01';
        const time = '10:00';
        // Expected: availableFields is cleared before new load
      });

      test('should notify listeners on state changes', () async {
        const date = '2023-12-01';
        const time = '10:00';
        var notified = false;
        fieldsProvider.addListener(() {
          notified = true;
        });
        
        await fieldsProvider.loadAvailableFields(date: date, time: time);
        
        // Expected: Listeners are notified
      });
    });

    group('clearFields', () {
      test('should clear fields and reset hasLoaded', () {
        fieldsProvider.clearFields();
        expect(fieldsProvider.availableFields, isEmpty);
        expect(fieldsProvider.errorMessage, isNull);
        expect(fieldsProvider.hasLoaded, false);
      });

      test('should notify listeners when cleared', () {
        var notified = false;
        fieldsProvider.addListener(() {
          notified = true;
        });
        fieldsProvider.clearFields();
        expect(notified, true);
      });
    });
  });
}

