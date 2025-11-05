import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/sport_provider.dart';
import 'package:sportsmatch_plus/services/sport_service.dart';
import 'package:sportsmatch_plus/models/sport.dart';

// Mock classes
class MockSportService extends Mock implements SportService {}

void main() {
  late SportProvider sportProvider;
  late MockSportService mockSportService;

  setUp(() {
    mockSportService = MockSportService();
    sportProvider = SportProvider(sportService: mockSportService);
  });

  group('SportProvider', () {
    group('initialization', () {
      test('should initialize with default values', () {
        expect(sportProvider.isLoading, false);
        expect(sportProvider.errorMessage, isNull);
        expect(sportProvider.sports, isEmpty);
      });
    });

    group('loadSports', () {
      test('should load sports successfully', () async {
        final expectedSports = [
          Sport(id: 1, name: 'Fútbol'),
          Sport(id: 2, name: 'Básquet'),
        ];
        
        when(() => mockSportService.fetchSports())
            .thenAnswer((_) async => expectedSports);
        
        await sportProvider.loadSports();
        
        expect(sportProvider.sports, expectedSports);
        expect(sportProvider.isLoading, false);
        expect(sportProvider.errorMessage, isNull);
      });

      test('should set loading state during load', () async {
        when(() => mockSportService.fetchSports())
            .thenAnswer((_) async => Future.delayed(
              const Duration(milliseconds: 100),
              () => <Sport>[],
            ));
        
        final future = sportProvider.loadSports();
        expect(sportProvider.isLoading, true);
        
        await future;
        expect(sportProvider.isLoading, false);
      });

      test('should clear error message on successful load', () async {
        // First set an error
        sportProvider.loadSports();
        await Future.delayed(const Duration(milliseconds: 50));
        
        when(() => mockSportService.fetchSports())
            .thenAnswer((_) async => [Sport(id: 1, name: 'Fútbol')]);
        
        await sportProvider.loadSports();
        expect(sportProvider.errorMessage, isNull);
      });

      test('should set error message when load fails', () async {
        when(() => mockSportService.fetchSports())
            .thenThrow(Exception('Network error'));
        
        await sportProvider.loadSports();
        
        expect(sportProvider.errorMessage, 'Error loading sports data');
        expect(sportProvider.sports, isEmpty);
      });

      test('should clear sports list before loading', () async {
        // Set some initial sports
        when(() => mockSportService.fetchSports())
            .thenAnswer((_) async => [Sport(id: 1, name: 'Fútbol')]);
        
        await sportProvider.loadSports();
        expect(sportProvider.sports.length, 1);
        
        // Load again with empty list
        when(() => mockSportService.fetchSports())
            .thenAnswer((_) async => <Sport>[]);
        
        await sportProvider.loadSports();
        expect(sportProvider.sports, isEmpty);
      });

      test('should handle empty sports list', () async {
        when(() => mockSportService.fetchSports())
            .thenAnswer((_) async => <Sport>[]);
        
        await sportProvider.loadSports();
        
        expect(sportProvider.sports, isEmpty);
        expect(sportProvider.errorMessage, isNull);
      });

      test('should handle service exceptions gracefully', () async {
        when(() => mockSportService.fetchSports())
            .thenThrow(Exception('Network error'));
        
        await sportProvider.loadSports();
        
        expect(sportProvider.errorMessage, 'Error loading sports data');
        expect(sportProvider.sports, isEmpty);
      });
    });
  });
}
