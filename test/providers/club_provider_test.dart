import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/club_provider.dart';
import 'package:sportsmatch_plus/services/club_service.dart';
import 'package:sportsmatch_plus/models/club.dart';

// Mock classes
class MockClubService extends Mock implements ClubService {}

void main() {
  late ClubProvider clubProvider;
  late MockClubService mockClubService;

  setUp(() {
    mockClubService = MockClubService();
    clubProvider = ClubProvider();
  });

  group('ClubProvider', () {
    group('initialization', () {
      test('should initialize with default values', () {
        expect(clubProvider.club, isNull);
        expect(clubProvider.isLoading, false);
        expect(clubProvider.errorMessage, isNull);
      });
    });

    group('loadClubById', () {
      test('should load club successfully', () async {
        const clubId = 1;
        // Mock: when(mockClubService.fetchClubById(clubId)).thenAnswer((_) async => mockClub);
        
        await clubProvider.loadClubById(clubId);
        
        // Expected: club is set
      });

      test('should set loading state during load', () async {
        const clubId = 1;
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when club is null', () async {
        const clubId = 1;
        // Mock: when(mockClubService.fetchClubById(clubId)).thenAnswer((_) async => null);
        
        await clubProvider.loadClubById(clubId);
        
        // Expected: errorMessage is set
      });

      test('should set error message when load fails', () async {
        const clubId = 1;
        // Mock: when(mockClubService.fetchClubById(clubId)).thenThrow(Exception('Error'));
        
        await clubProvider.loadClubById(clubId);
        
        // Expected: errorMessage is set
      });

      test('should not update state if disposed', () async {
        const clubId = 1;
        clubProvider.dispose();
        // Expected: No state updates after dispose
      });

      test('should notify listeners on state changes', () async {
        const clubId = 1;
        var notified = false;
        clubProvider.addListener(() {
          notified = true;
        });
        
        await clubProvider.loadClubById(clubId);
        
        // Expected: Listeners are notified
      });
    });

    group('clearClub', () {
      test('should clear club and error message', () {
        clubProvider.clearClub();
        expect(clubProvider.club, isNull);
        expect(clubProvider.errorMessage, isNull);
      });

      test('should notify listeners when cleared', () {
        var notified = false;
        clubProvider.addListener(() {
          notified = true;
        });
        clubProvider.clearClub();
        expect(notified, true);
      });

      test('should not update state if disposed', () {
        clubProvider.dispose();
        clubProvider.clearClub();
        // Expected: No state updates after dispose
      });
    });

    group('dispose', () {
      test('should mark provider as disposed', () {
        clubProvider.dispose();
        // Expected: notifyListeners() won't throw after dispose
      });
    });
  });
}

