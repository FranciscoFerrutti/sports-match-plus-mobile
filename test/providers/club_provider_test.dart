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
    clubProvider = ClubProvider(clubService: mockClubService);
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
        final mockClub = Club(
          id: clubId,
          name: 'Test Club',
          phoneNumber: '1234567890',
          email: 'club@example.com',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        when(() => mockClubService.fetchClubById(clubId))
            .thenAnswer((_) async => mockClub);
        
        await clubProvider.loadClubById(clubId);
        
        expect(clubProvider.club, mockClub);
        expect(clubProvider.isLoading, false);
      });

      test('should set loading state during load', () async {
        const clubId = 1;
        final mockClub = Club(
          id: clubId,
          name: 'Test Club',
          phoneNumber: '1234567890',
          email: 'club@example.com',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        when(() => mockClubService.fetchClubById(clubId))
            .thenAnswer((_) async => Future.delayed(
              const Duration(milliseconds: 100),
              () => mockClub,
            ));
        
        final future = clubProvider.loadClubById(clubId);
        expect(clubProvider.isLoading, true);
        
        await future;
        expect(clubProvider.isLoading, false);
      });

      test('should set error message when club is null', () async {
        const clubId = 1;
        
        when(() => mockClubService.fetchClubById(clubId))
            .thenAnswer((_) async => null);
        
        await clubProvider.loadClubById(clubId);
        
        expect(clubProvider.errorMessage, 'No se pudo cargar la información del club');
        expect(clubProvider.club, isNull);
      });

      test('should set error message when load fails', () async {
        const clubId = 1;
        
        when(() => mockClubService.fetchClubById(clubId))
            .thenThrow(Exception('Error'));
        
        await clubProvider.loadClubById(clubId);
        
        expect(clubProvider.errorMessage, contains('Error al cargar el club'));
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
    });

    group('dispose', () {
      test('should mark provider as disposed', () {
        clubProvider.dispose();
        // Should not throw when calling methods after dispose
        clubProvider.clearClub();
      });
    });
  });
}
