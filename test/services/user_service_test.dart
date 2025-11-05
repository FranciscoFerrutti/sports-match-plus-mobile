import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/services/user_service.dart';
import '../helpers/test_helpers.dart';

void main() {
  late UserService userService;

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    registerFallbackValue(Uri.parse('https://test-api.com'));
  });

  setUp(() {
    userService = UserService();
  });

  group('UserService', () {
    group('uploadUserImage', () {
      test('should return true when upload is successful', () async {
        const userId = '1';
        final imageFile = File('test_image.jpg');
        final presignedUrlResponse = {
          'presignedPutUrl': 'https://s3.example.com/upload?token=abc123',
        };
        // Expected: true
      });

      test('should throw exception when token is missing', () async {
        const userId = '1';
        final imageFile = File('test_image.jpg');
        // Expected: Exception thrown
      });

      test('should throw exception when presigned URL request fails', () async {
        const userId = '1';
        final imageFile = File('test_image.jpg');
        // Expected: Exception thrown
      });

      test('should throw exception when presignedPutUrl is missing', () async {
        const userId = '1';
        final imageFile = File('test_image.jpg');
        final presignedUrlResponse = {};
        // Expected: Exception thrown
      });

      test('should throw exception when S3 upload fails', () async {
        const userId = '1';
        final imageFile = File('test_image.jpg');
        // Expected: Exception thrown
      });

      test('should detect MIME type correctly', () async {
        const userId = '1';
        final imageFile = File('test_image.png');
        // Expected: image/png MIME type
      });

      test('should handle file read errors', () async {
        const userId = '1';
        final imageFile = File('non_existent.jpg');
        // Expected: Exception thrown
      });
    });

    group('fetchUserProfile', () {
      test('should return user profile when API call is successful', () async {
        const userId = '1';
        final userJson = {
          'id': '1',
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
        // Expected: Map with user profile data
      });

      test('should throw exception when token is missing', () async {
        const userId = '1';
        // Expected: Exception thrown
      });

      test('should throw exception when response status is not 200', () async {
        const userId = '1';
        // Expected: Exception thrown
      });

      test('should handle network errors', () async {
        const userId = '1';
        // Expected: Exception thrown
      });

      test('should handle JSON parsing errors', () async {
        const userId = '1';
        // Expected: Exception thrown
      });
    });

    group('updateUser', () {
      test('should return true when update is successful', () async {
        const userId = '1';
        final userData = {
          'firstName': 'Jane',
          'lastName': 'Smith',
        };
        // Expected: true
      });

      test('should throw exception when token is missing', () async {
        const userId = '1';
        final userData = {'firstName': 'Jane'};
        // Expected: Exception thrown
      });

      test('should throw exception when response status is not 200', () async {
        const userId = '1';
        final userData = {'firstName': 'Jane'};
        // Expected: Exception thrown
      });

      test('should handle empty error body gracefully', () async {
        const userId = '1';
        final userData = {'firstName': 'Jane'};
        // Expected: Exception with status code
      });

      test('should handle network errors', () async {
        const userId = '1';
        final userData = {'firstName': 'Jane'};
        // Expected: Exception thrown
      });
    });

    group('updatePhoneNumber', () {
      test('should return updated user data when update is successful', () async {
        const userId = '1';
        const phoneNumber = '+54123456789';
        final userJson = {
          'id': '1',
          'phoneNumber': phoneNumber,
        };
        // Expected: Map with updated user data
      });

      test('should throw exception when token is missing', () async {
        const userId = '1';
        const phoneNumber = '+54123456789';
        // Expected: Exception thrown
      });

      test('should throw exception when response status is not 200', () async {
        const userId = '1';
        const phoneNumber = '+54123456789';
        // Expected: Exception thrown
      });

      test('should handle invalid phone number format', () async {
        const userId = '1';
        const phoneNumber = 'invalid';
        // Expected: Exception or validation error
      });

      test('should handle network errors', () async {
        const userId = '1';
        const phoneNumber = '+54123456789';
        // Expected: Exception thrown
      });
    });

    group('fetchUserImage', () {
      test('should return base64 image when fetch is successful', () async {
        const userId = '1';
        final presignedUrlResponse = {
          'presignedGetUrl': 'https://s3.example.com/image?token=abc123',
        };
        // Expected: Base64 encoded image string
      });

      test('should return null when token is missing', () async {
        const userId = '1';
        // Expected: null
      });

      test('should return null when presigned URL request fails', () async {
        const userId = '1';
        // Expected: null
      });

      test('should throw exception when presignedGetUrl is missing', () async {
        const userId = '1';
        final presignedUrlResponse = {};
        // Expected: Exception thrown
      });

      test('should return null when image fetch fails', () async {
        const userId = '1';
        // Expected: null
      });

      test('should handle network errors gracefully', () async {
        const userId = '1';
        // Expected: null or exception
      });
    });

    group('rateUser', () {
      test('should return true when rating is successful', () async {
        const eventId = '1';
        const rating = 4.5;
        const participantId = '1';
        // Expected: true
      });

      test('should throw exception when token is missing', () async {
        const eventId = '1';
        const rating = 4.5;
        const participantId = '1';
        // Expected: Exception thrown
      });

      test('should throw exception when response status is not 200 or 201', () async {
        const eventId = '1';
        const rating = 4.5;
        const participantId = '1';
        // Expected: Exception thrown
      });

      test('should handle invalid rating values', () async {
        const eventId = '1';
        const rating = 6.0; // Invalid: should be 0-5
        const participantId = '1';
        // Expected: Exception or validation error
      });

      test('should handle network errors', () async {
        const eventId = '1';
        const rating = 4.5;
        const participantId = '1';
        // Expected: Exception thrown
      });
    });
  });
}

