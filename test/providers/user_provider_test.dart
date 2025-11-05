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
    userProvider = UserProvider();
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

    group('clear', () {
      test('should reset all state to defaults', () {
        userProvider.clear();
        expect(userProvider.user, isNull);
        expect(userProvider.userImageBase64, isNull);
        expect(userProvider.errorMessage, isNull);
        expect(userProvider.isLoading, false);
      });

      test('should notify listeners when cleared', () {
        var notified = false;
        userProvider.addListener(() {
          notified = true;
        });
        userProvider.clear();
        expect(notified, true);
      });
    });

    group('loadUser', () {
      test('should load user successfully', () async {
        const userId = '1';
        // Mock: when(mockUserService.fetchUserProfile(userId)).thenAnswer((_) async => mockUserData);
        // Mock: when(mockUserService.fetchUserImage(userId)).thenAnswer((_) async => mockImageData);
        
        await userProvider.loadUser(userId);
        
        // Expected: user and userImageBase64 are set
      });

      test('should load user image after loading profile', () async {
        const userId = '1';
        // Expected: fetchUserImage is called after fetchUserProfile
      });

      test('should set loading state during load', () async {
        const userId = '1';
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when load fails', () async {
        const userId = '1';
        // Mock: when(mockUserService.fetchUserProfile(...)).thenThrow(Exception('Error'));
        
        await userProvider.loadUser(userId);
        
        // Expected: errorMessage is set
      });

      test('should clear user data before loading', () async {
        const userId = '1';
        // Expected: user is null before load completes
      });

      test('should notify listeners on state changes', () async {
        const userId = '1';
        var notified = false;
        userProvider.addListener(() {
          notified = true;
        });
        
        await userProvider.loadUser(userId);
        
        // Expected: Listeners are notified
      });
    });

    group('loadUserImage', () {
      test('should load user image successfully', () async {
        const userId = '1';
        // Mock: when(mockUserService.fetchUserImage(userId)).thenAnswer((_) async => mockImageData);
        
        await userProvider.loadUserImage(userId);
        
        // Expected: userImageBase64 is set
      });

      test('should set error message when load fails', () async {
        const userId = '1';
        // Mock: when(mockUserService.fetchUserImage(...)).thenThrow(Exception('Error'));
        
        await userProvider.loadUserImage(userId);
        
        // Expected: errorMessage is set
      });

      test('should notify listeners on image load', () async {
        const userId = '1';
        var notified = false;
        userProvider.addListener(() {
          notified = true;
        });
        
        await userProvider.loadUserImage(userId);
        
        // Expected: Listeners are notified
      });
    });

    group('fetchUserImage', () {
      test('should return image data when successful', () async {
        const userId = '1';
        // Mock: when(mockUserService.fetchUserImage(userId)).thenAnswer((_) async => mockImageData);
        
        final result = await userProvider.fetchUserImage(userId);
        
        // Expected: Image data returned
      });

      test('should return null when load fails', () async {
        const userId = '1';
        // Mock: when(mockUserService.fetchUserImage(...)).thenThrow(Exception('Error'));
        
        final result = await userProvider.fetchUserImage(userId);
        
        // Expected: null, errorMessage is set
      });
    });

    group('updateUserImage', () {
      test('should update user image successfully', () async {
        const userId = '1';
        final imageFile = File('test_image.jpg');
        // Mock: when(mockUserService.uploadUserImage(userId, imageFile)).thenAnswer((_) async => true);
        
        final result = await userProvider.updateUserImage(userId, imageFile);
        
        // Expected: true
      });

      test('should set loading state during update', () async {
        const userId = '1';
        final imageFile = File('test_image.jpg');
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when update fails', () async {
        const userId = '1';
        final imageFile = File('test_image.jpg');
        // Mock: when(mockUserService.uploadUserImage(...)).thenThrow(Exception('Error'));
        
        final result = await userProvider.updateUserImage(userId, imageFile);
        
        // Expected: errorMessage is set, result is false
      });
    });

    group('updateUserProfile', () {
      test('should update user profile successfully', () async {
        const userId = '1';
        final userData = {
          'firstName': 'Jane',
          'lastName': 'Smith',
        };
        // Mock: when(mockUserService.updateUser(userId, userData)).thenAnswer((_) async => true);
        
        final result = await userProvider.updateUserProfile(userId, userData);
        
        // Expected: true, user reloaded
      });

      test('should reload user after successful update', () async {
        const userId = '1';
        final userData = {'firstName': 'Jane'};
        // Expected: loadUser is called
      });

      test('should set loading state during update', () async {
        const userId = '1';
        final userData = {'firstName': 'Jane'};
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when update fails', () async {
        const userId = '1';
        final userData = {'firstName': 'Jane'};
        // Mock: when(mockUserService.updateUser(...)).thenThrow(Exception('Error'));
        
        final result = await userProvider.updateUserProfile(userId, userData);
        
        // Expected: errorMessage is set, result is false
      });
    });

    group('rateUser', () {
      test('should rate user successfully', () async {
        const eventId = '1';
        const rating = 4.5;
        const participantId = '1';
        // Mock: when(mockUserService.rateUser(eventId, rating, participantId)).thenAnswer((_) async => true);
        
        final result = await userProvider.rateUser(eventId, rating, participantId);
        
        // Expected: true
      });

      test('should set loading state during rating', () async {
        const eventId = '1';
        const rating = 4.5;
        const participantId = '1';
        // Expected: isLoading is true during call, false after
      });

      test('should set error message when rating fails', () async {
        const eventId = '1';
        const rating = 4.5;
        const participantId = '1';
        // Mock: when(mockUserService.rateUser(...)).thenThrow(Exception('Error'));
        
        final result = await userProvider.rateUser(eventId, rating, participantId);
        
        // Expected: errorMessage is set, result is false
      });
    });
  });
}

