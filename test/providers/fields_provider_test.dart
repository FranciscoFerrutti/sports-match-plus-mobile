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
    fieldsProvider = FieldsProvider(
      fieldService: mockFieldService,
      clubService: mockClubService,
    );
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

    group('loadAvailableFields', () {
      test('should load available fields successfully', () async {
        const date = '2023-12-01';
        const time = '10:00';
        final mockFields = [
          Field(
            id: 1,
            name: 'Field 1',
            cost: 100.0,
            capacity: 10,
            clubId: 1,
            slotDuration: 60,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        ];
        final mockClubs = [
          Club(
            id: 1,
            name: 'Club 1',
            phoneNumber: '1234567890',
            email: 'club@example.com',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        ];
        
        when(() => mockFieldService.getAvailableFields(
          date: date,
          time: time,
          location: null,
          sport: null,
        )).thenAnswer((_) async => mockFields);
        
        when(() => mockClubService.fetchClubs())
            .thenAnswer((_) async => mockClubs);
        
        await fieldsProvider.loadAvailableFields(date: date, time: time);
        
        expect(fieldsProvider.availableFields.length, 1);
        expect(fieldsProvider.hasLoaded, true);
        expect(fieldsProvider.isLoading, false);
      });

      test('should set error message when load fails', () async {
        const date = '2023-12-01';
        const time = '10:00';
        
        when(() => mockFieldService.getAvailableFields(
          date: date,
          time: time,
          location: null,
          sport: null,
        )).thenThrow(Exception('Error'));
        
        await fieldsProvider.loadAvailableFields(date: date, time: time);
        
        expect(fieldsProvider.errorMessage, contains('Error cargando canchas disponibles'));
        expect(fieldsProvider.hasLoaded, true);
      });
    });
  });
}
