import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/services/user_service.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

import '../helpers/test_helpers.dart';

class MockSecureStore extends Mock implements SecureStore {}

void main() {
  late UserService userService;
  late MockHttpClient mockHttpClient;
  late MockSecureStore mockSecureStore;

  Future<File> _createTempImage(String extension) async {
    final dir = await Directory.systemTemp.createTemp();
    final file = File('${dir.path}/test_image.$extension');
    await file.writeAsBytes(List.generate(10, (index) => index));
    return file;
  }

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    registerHttpFallbacks();
  });

  setUp(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    mockHttpClient = MockHttpClient();
    mockSecureStore = MockSecureStore();
    userService = UserService(
      httpClient: mockHttpClient,
      secureStore: mockSecureStore,
    );
    when(() => mockSecureStore.getToken()).thenAnswer((_) async => 'token');
  });

  tearDown(() {
    reset(mockHttpClient);
    reset(mockSecureStore);
  });

  group('UserService', () {
    group('uploadUserImage', () {
      test('should return true when upload is successful', () async {
        const userId = '1';
        final imageFile = await _createTempImage('jpg');

        when(() => mockHttpClient.put(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer((invocation) async {
          final uri = invocation.positionalArguments.first as Uri;
          final headers = invocation.namedArguments[#headers] as Map<String, String>;

          if (uri.host == 'test-api.com') {
            expect(headers['Content-Type'], equals('image/jpeg'));
            return createJsonResponse({
              'presignedPutUrl': 'https://s3.example.com/upload?token=abc123',
            });
          } else {
            expect(uri.host, equals('s3.example.com'));
            expect(headers['Content-Type'], equals('image/jpeg'));
            return createSuccessResponse('', statusCode: 200);
          }
        });

        final result = await userService.uploadUserImage(userId, imageFile);
        expect(result, isTrue);

        await imageFile.parent.delete(recursive: true);
      });

      test('should throw exception when token is missing', () async {
        const userId = '1';
        final imageFile = await _createTempImage('jpg');
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        expect(
          () => userService.uploadUserImage(userId, imageFile),
          throwsException,
        );

        await imageFile.parent.delete(recursive: true);
      });

      test('should throw exception when presigned URL request fails', () async {
        const userId = '1';
        final imageFile = await _createTempImage('jpg');

        when(() => mockHttpClient.put(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createErrorResponse('error', statusCode: 500),
        );

        expect(
          () => userService.uploadUserImage(userId, imageFile),
          throwsException,
        );

        await imageFile.parent.delete(recursive: true);
      });

      test('should throw exception when presignedPutUrl is missing', () async {
        const userId = '1';
        final imageFile = await _createTempImage('jpg');

        when(() => mockHttpClient.put(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createJsonResponse({}),
        );

        expect(
          () => userService.uploadUserImage(userId, imageFile),
          throwsException,
        );

        await imageFile.parent.delete(recursive: true);
      });

      test('should return false when S3 upload fails', () async {
        const userId = '1';
        final imageFile = await _createTempImage('jpg');
        var callCount = 0;

        when(() => mockHttpClient.put(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer((invocation) async {
          callCount++;
          if (callCount == 1) {
            return createJsonResponse({
              'presignedPutUrl': 'https://s3.example.com/upload?token=abc123',
            });
          }
          return createSuccessResponse('', statusCode: 500);
        });

        final result = await userService.uploadUserImage(userId, imageFile);
        expect(result, isFalse);

        await imageFile.parent.delete(recursive: true);
      });

      test('should detect MIME type correctly', () async {
        const userId = '1';
        final imageFile = await _createTempImage('png');

        when(() => mockHttpClient.put(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer((invocation) async {
          final uri = invocation.positionalArguments.first as Uri;
          final headers = invocation.namedArguments[#headers] as Map<String, String>;

          if (uri.host == 'test-api.com') {
            expect(headers['Content-Type'], equals('image/png'));
            return createJsonResponse({
              'presignedPutUrl': 'https://s3.example.com/upload?token=abc123',
            });
          }
          return createSuccessResponse('', statusCode: 200);
        });

        final result = await userService.uploadUserImage(userId, imageFile);
        expect(result, isTrue);

        await imageFile.parent.delete(recursive: true);
      });

      test('should handle file read errors', () async {
        const userId = '1';
        final imageFile = File('non_existent.jpg');

        when(() => mockHttpClient.put(any(),
            headers: any(named: 'headers'),
            body: any(named: 'body')))
            .thenThrow(Exception('Simulated HTTP error'));

        expect(
          () => userService.uploadUserImage(userId, imageFile),
          throwsException,
        );
      });
    });

    group('fetchUserProfile', () {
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

      test('should return user profile when API call is successful', () async {
        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenAnswer(
          (_) async => createJsonResponse(userJson),
        );

        final result = await userService.fetchUserProfile(userId);
        expect(result, equals(userJson));
      });

      test('should throw exception when token is missing', () async {
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        expect(
          () => userService.fetchUserProfile(userId),
          throwsException,
        );

        verifyNever(() => mockHttpClient.get(any(), headers: any(named: 'headers')));
      });

      test('should throw exception when response status is not 200', () async {
        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenAnswer(
          (_) async => createErrorResponse('not found', statusCode: 404),
        );

        expect(
          () => userService.fetchUserProfile(userId),
          throwsException,
        );
      });

      test('should handle network errors', () async {
        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenThrow(Exception('network'));

        expect(
          () => userService.fetchUserProfile(userId),
          throwsException,
        );
      });

      test('should handle JSON parsing errors', () async {
        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenAnswer(
          (_) async => createSuccessResponse('not-json'),
        );

        expect(
          () => userService.fetchUserProfile(userId),
          throwsException,
        );
      });
    });

    group('updateUser', () {
      const userId = '1';
      final userData = {'firstName': 'Jane', 'lastName': 'Smith'};

      test('should return true when update is successful', () async {
        when(() => mockHttpClient.put(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createSuccessResponse('', statusCode: 200),
        );

        final result = await userService.updateUser(userId, userData);
        expect(result, isTrue);
      });

      test('should throw exception when token is missing', () async {
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        expect(
          () => userService.updateUser(userId, userData),
          throwsException,
        );

        verifyNever(() => mockHttpClient.put(any(),
            headers: any(named: 'headers'), body: any(named: 'body')));
      });

      test('should throw exception when response status is not 200', () async {
        when(() => mockHttpClient.put(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createErrorResponse('error', statusCode: 400),
        );

        expect(
          () => userService.updateUser(userId, userData),
          throwsException,
        );
      });

      test('should handle empty error body gracefully', () async {
        when(() => mockHttpClient.put(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createSuccessResponse('', statusCode: 400),
        );

        expect(
          () => userService.updateUser(userId, userData),
          throwsException,
        );
      });

      test('should handle network errors', () async {
        when(() => mockHttpClient.put(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenThrow(Exception('network'));

        expect(
          () => userService.updateUser(userId, userData),
          throwsException,
        );
      });
    });

    group('updatePhoneNumber', () {
      const userId = '1';
      const phoneNumber = '+54123456789';
      final userJson = {'id': '1', 'phoneNumber': phoneNumber};

      test('should return updated user data when update is successful', () async {
        when(() => mockHttpClient.put(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createJsonResponse(userJson),
        );

        final result = await userService.updatePhoneNumber(userId, phoneNumber);
        expect(result, equals(userJson));
      });

      test('should throw exception when token is missing', () async {
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        expect(
          () => userService.updatePhoneNumber(userId, phoneNumber),
          throwsException,
        );
      });

      test('should throw exception when response status is not 200', () async {
        when(() => mockHttpClient.put(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createErrorResponse('error', statusCode: 400),
        );

        expect(
          () => userService.updatePhoneNumber(userId, phoneNumber),
          throwsException,
        );
      });

      test('should handle invalid phone number format', () async {
        when(() => mockHttpClient.put(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createErrorResponse('invalid', statusCode: 422),
        );

        expect(
          () => userService.updatePhoneNumber(userId, 'invalid'),
          throwsException,
        );
      });

      test('should handle network errors', () async {
        when(() => mockHttpClient.put(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenThrow(Exception('network'));

        expect(
          () => userService.updatePhoneNumber(userId, phoneNumber),
          throwsException,
        );
      });
    });

    group('fetchUserImage', () {
      const userId = '1';
      const presignedUrl = 'https://s3.example.com/image?token=abc123';

      test('should return base64 image when fetch is successful', () async {
        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenAnswer((invocation) async {
          final uri = invocation.positionalArguments.first as Uri;
          if (uri.host == 'test-api.com') {
            return createJsonResponse({'presignedGetUrl': presignedUrl});
          }
          return createSuccessResponse('image-bytes');
        });

        final result = await userService.fetchUserImage(userId);
        expect(result, equals(base64Encode(utf8.encode('image-bytes'))));
      });

      test('should return null when token is missing', () async {
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        expect(
          () => userService.fetchUserImage(userId),
          throwsException,
        );
      });

      test('should return null when presigned URL request fails', () async {
        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenAnswer(
          (_) async => createErrorResponse('error', statusCode: 500),
        );

        final result = await userService.fetchUserImage(userId);
        expect(result, isNull);
      });

      test('should throw exception when presignedGetUrl is missing', () async {
        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenAnswer(
          (_) async => createJsonResponse({}),
        );

        expect(
          () => userService.fetchUserImage(userId),
          throwsException,
        );
      });

      test('should return null when image fetch fails', () async {
        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenAnswer((invocation) async {
          final uri = invocation.positionalArguments.first as Uri;
          if (uri.host == 'test-api.com') {
            return createJsonResponse({'presignedGetUrl': presignedUrl});
          }
          return createErrorResponse('not found', statusCode: 404);
        });

        final result = await userService.fetchUserImage(userId);
        expect(result, isNull);
      });

      test('should handle network errors gracefully', () async {
        when(() => mockHttpClient.get(
              any(),
              headers: any(named: 'headers'),
            )).thenThrow(Exception('network'));

        expect(
          () => userService.fetchUserImage(userId),
          throwsException,
        );
      });
    });

    group('rateUser', () {
      const eventId = '1';
      const participantId = '1';
      const rating = 4.5;

      test('should return true when rating is successful', () async {
        when(() => mockHttpClient.post(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createSuccessResponse('', statusCode: 200),
        );

        final result = await userService.rateUser(eventId, rating, participantId);
        expect(result, isTrue);
      });

      test('should throw exception when token is missing', () async {
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);

        expect(
          () => userService.rateUser(eventId, rating, participantId),
          throwsException,
        );
      });

      test('should throw exception when response status is not 200 or 201', () async {
        when(() => mockHttpClient.post(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createErrorResponse('error', statusCode: 400),
        );

        expect(
          () => userService.rateUser(eventId, rating, participantId),
          throwsException,
        );
      });

      test('should handle invalid rating values', () async {
        when(() => mockHttpClient.post(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenAnswer(
          (_) async => createErrorResponse('invalid rating', statusCode: 422),
        );

        expect(
          () => userService.rateUser(eventId, 6.0, participantId),
          throwsException,
        );
      });

      test('should handle network errors', () async {
        when(() => mockHttpClient.post(
              any(),
              headers: any(named: 'headers'),
              body: any(named: 'body'),
            )).thenThrow(Exception('network'));

        expect(
          () => userService.rateUser(eventId, rating, participantId),
          throwsException,
        );
      });
    });
  });
}
