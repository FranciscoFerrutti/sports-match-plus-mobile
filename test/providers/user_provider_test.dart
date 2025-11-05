import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/user_provider.dart';
import 'package:sportsmatch_plus/services/user_service.dart';
import 'package:sportsmatch_plus/models/user.dart';

// Mock classes
class MockUserService extends Mock implements UserService {}

void main() {
  late UserProvider userProvider;
  late MockUserService mockUserService;

  setUp(() {
    mockUserService = MockUserService();
    userProvider = UserProvider(userService: mockUserService);
  });

  group('UserProvider', () {
    group('initialization', () {
      test('should initialize with default values', () {
        expect(userProvider.user, isNull);
        expect(userProvider.userImageBase64, isNull);
        expect(userProvider.isLoading, false);
        expect(userProvider.errorMessage, isNull);
      });
    });

    group('loadUser', () {
      test('should load user successfully', () async {
        const userId = '1';
        final userJson = {
          'id': userId,
          'firstName': 'John',
          'lastName': 'Doe',
          'email': 'john@example.com',
          'phoneNumber': '1234567890',
          'country': 'Argentina',
          'birthDate': '1990-01-01',
          'rating': {'rate': 4.5, 'count': 10},
          'matchesPlayed': 5,
          'sports': [1, 2],
          'locations': ['Palermo'],
        };
        
        when(() => mockUserService.fetchUserProfile(userId))
            .thenAnswer((_) async => userJson);
        when(() => mockUserService.fetchUserImage(userId))
            .thenAnswer((_) async => 'base64image');
        
        await userProvider.loadUser(userId);
        
        expect(userProvider.user, isNotNull);
        expect(userProvider.user?.id, userId);
        expect(userProvider.userImageBase64, 'base64image');
        expect(userProvider.isLoading, false);
      });

      test('should set error message when load fails', () async {
        const userId = '1';
        
        when(() => mockUserService.fetchUserProfile(userId))
            .thenThrow(Exception('Error'));
        
        await userProvider.loadUser(userId);
        
        expect(userProvider.errorMessage, 'Error loading user data');
        expect(userProvider.user, isNull);
      });
    });

    group('updateUserProfile', () {
      test('should update user profile successfully', () async {
        const userId = '1';
        final userData = {
          'firstName': 'Jane',
          'lastName': 'Smith',
        };
        final userJson = {
          'id': userId,
          'firstName': 'Jane',
          'lastName': 'Smith',
          'email': 'jane@example.com',
          'phoneNumber': '1234567890',
          'country': 'Argentina',
          'birthDate': '1990-01-01',
          'rating': {'rate': 0.0, 'count': 0},
          'matchesPlayed': 0,
          'sports': [],
          'locations': [],
        };
        
        when(() => mockUserService.updateUser(userId, userData))
            .thenAnswer((_) async => true);
        when(() => mockUserService.fetchUserProfile(userId))
            .thenAnswer((_) async => userJson);
        when(() => mockUserService.fetchUserImage(userId))
            .thenAnswer((_) async => null);
        
        final result = await userProvider.updateUserProfile(userId, userData);
        
        expect(result, true);
        expect(userProvider.user?.firstName, 'Jane');
      });
    });

    group('rateUser', () {
      test('should rate user successfully', () async {
        const eventId = '1';
        const rating = 4.5;
        const participantId = '1';
        
        when(() => mockUserService.rateUser(eventId, rating, participantId))
            .thenAnswer((_) async => true);
        
        final result = await userProvider.rateUser(eventId, rating, participantId);
        
        expect(result, true);
        expect(userProvider.isLoading, false);
      });
    });
  });
}
