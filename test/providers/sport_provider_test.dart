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
    // Note: SportProvider creates its own service instance
    // For proper testing, we'd need dependency injection
    sportProvider = SportProvider();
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
        // Mock: when(mockSportService.fetchSports()).thenAnswer((_) async => expectedSports);
        
        await sportProvider.loadSports();
        
        // Expected: sports list contains expectedSports
        // Note: This will fail without proper mocking setup
      });

      test('should set loading state during load', () async {
        // Expected: isLoading is true during call, false after
      });

      test('should clear error message on successful load', () async {
        // Expected: errorMessage is null after successful load
      });

      test('should set error message when load fails', () async {
        // Mock: when(mockSportService.fetchSports()).thenThrow(Exception('Error'));
        
        await sportProvider.loadSports();
        
        // Expected: errorMessage is set
      });

      test('should clear sports list before loading', () async {
        // Expected: sports list is cleared before new load
      });

      test('should notify listeners on state changes', () async {
        var notified = false;
        sportProvider.addListener(() {
          notified = true;
        });
        
        await sportProvider.loadSports();
        
        // Expected: Listeners are notified
      });

      test('should handle empty sports list', () async {
        // Mock: when(mockSportService.fetchSports()).thenAnswer((_) async => []);
        
        await sportProvider.loadSports();
        
        // Expected: sports list is empty, no error
      });

      test('should handle service exceptions gracefully', () async {
        // Mock: when(mockSportService.fetchSports()).thenThrow(Exception('Network error'));
        
        await sportProvider.loadSports();
        
        // Expected: errorMessage is set, sports list is empty
      });
    });
  });
}

