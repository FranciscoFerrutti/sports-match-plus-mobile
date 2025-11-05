import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sportsmatch_plus/services/auth_service.dart';
import '../helpers/test_helpers.dart';

void main() {
  late AuthService authService;
  late MockHttpClient mockHttpClient;

  setUpAll(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    registerHttpFallbacks();
  });

  setUp(() async {
    dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
    mockHttpClient = MockHttpClient();
    authService = AuthService(httpClient: mockHttpClient);
  });

  group('AuthService', () {
    group('login', () {
      test('should return success with token and user data when login is successful', () async {
        // Arrange
        final email = 'test@example.com';
        final password = 'password123';
        final token = 'test-token-123';
        final userJson = {
          'id': '1',
          'firstName': 'John',
          'lastName': 'Doe',
          'email': email,
          'phoneNumber': '1234567890',
          'country': 'Argentina',
          'birthDate': '1990-01-01',
          'rating': {'rate': 4.5, 'count': 10},
          'matchesPlayed': 5,
          'sports': [1, 2],
          'locations': ['Palermo'],
        };

        when(() => mockHttpClient.get(
          any(),
          headers: any(named: 'headers'),
        )).thenAnswer((_) async => createJsonResponse(
          {'user': userJson},
          headers: {'c-api-key': token},
        ));

        final result = await authService.login(email, password);

        expect(result, {
          'success': true,
          'token': token,
          'user': userJson,
        });

        final capturedHeaders = verify(() => mockHttpClient.get(
          Uri.parse('https://test-api.com/auth'),
          headers: captureAny(named: 'headers'),
        )).captured.single as Map<String, String>;

        expect(
          capturedHeaders['c-basic-auth'],
          equals(base64Encode(utf8.encode('$email:$password'))),
        );
      });

      test('should return error when API URL is not configured', () async {
        dotenv.testLoad(fileInput: '');
        final result = await authService.login('test@example.com', 'password123');

        expect(result, {
          'success': false,
          'error': 'ENV_NOT_INITIALIZED',
        });

        dotenv.testLoad(fileInput: 'API_URL=https://test-api.com');
        verifyNever(() => mockHttpClient.get(any(), headers: any(named: 'headers')));
      });

      test('should return error when response status is 204', () async {
        final email = 'test@example.com';
        final password = 'password123';

        when(() => mockHttpClient.get(
          any(),
          headers: any(named: 'headers'),
        )).thenAnswer((_) async => http.Response('', 204));

        final result = await authService.login(email, password);

        expect(result, {
          'success': false,
          'error': 'USER_DATA_MISSING',
        });
      });

      test('should return error when token is missing in response headers', () async {
        final email = 'test@example.com';
        final password = 'password123';
        final userJson = {
          'id': '1',
          'firstName': 'John',
          'lastName': 'Doe',
          'email': email,
          'phoneNumber': '1234567890',
          'country': 'Argentina',
          'birthDate': '1990-01-01',
        };

        when(() => mockHttpClient.get(
          any(),
          headers: any(named: 'headers'),
        )).thenAnswer((_) async => createJsonResponse({'user': userJson}));

        final result = await authService.login(email, password);

        expect(result, {
          'success': false,
          'error': 'TOKEN_NOT_FOUND',
        });
      });

      test('should return error when user data is missing', () async {
        final email = 'test@example.com';
        final password = 'password123';

        when(() => mockHttpClient.get(
          any(),
          headers: any(named: 'headers'),
        )).thenAnswer((_) async => createJsonResponse(
          {},
          headers: {'c-api-key': 'token'},
        ));

        final result = await authService.login(email, password);

        expect(result, {
          'success': false,
          'error': 'USER_DATA_MISSING',
        });
      });

      test('should return error when user data is incomplete', () async {
        final email = 'test@example.com';
        final password = 'password123';
        final userJson = {
          'id': '1',
          'firstName': 'John',
          'lastName': 'Doe',
          'email': email,
          'phoneNumber': '',
          'country': 'Argentina',
          'birthDate': '1990-01-01',
        };

        when(() => mockHttpClient.get(
          any(),
          headers: any(named: 'headers'),
        )).thenAnswer((_) async => createJsonResponse(
          {'user': userJson},
          headers: {'c-api-key': 'token'},
        ));

        final result = await authService.login(email, password);

        expect(result, {
          'success': false,
          'error': 'USER_DATA_INCOMPLETE',
        });
      });

      test('should return error when response status is 400 or higher', () async {
        final email = 'test@example.com';
        final password = 'password123';

        when(() => mockHttpClient.get(
          any(),
          headers: any(named: 'headers'),
        )).thenAnswer((_) async => createJsonResponse(
          {'message': 'Invalid credentials'},
          statusCode: 401,
        ));

        final result = await authService.login(email, password);

        expect(result, {
          'success': false,
          'error': 'Invalid credentials',
        });
      });

      test('should return NETWORK_ERROR when exception occurs', () async {
        final email = 'test@example.com';
        final password = 'password123';

        when(() => mockHttpClient.get(
          any(),
          headers: any(named: 'headers'),
        )).thenThrow(Exception('Network error'));

        final result = await authService.login(email, password);

        expect(result, {
          'success': false,
          'error': 'NETWORK_ERROR',
        });
      });
    });

    group('register', () {
      test('should return ok: true when registration is successful (201)', () async {
        final registrationData = {
          'email': 'newuser@example.com',
          'password': 'password123',
          'firstName': 'Jane',
          'lastName': 'Smith',
        };

        when(() => mockHttpClient.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        )).thenAnswer((_) async => http.Response('{}', 201));

        final result = await authService.register(registrationData);

        expect(result, {'ok': true});

        final capturedBody = verify(() => mockHttpClient.post(
          Uri.parse('https://test-api.com/auth'),
          headers: captureAny(named: 'headers'),
          body: captureAny(named: 'body'),
        )).captured.last as String;
        expect(jsonDecode(capturedBody), equals(registrationData));
      });

      test('should return error with status code when registration fails', () async {
        final registrationData = {
          'email': 'existing@example.com',
          'password': 'password123',
        };

        when(() => mockHttpClient.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        )).thenAnswer((_) async => createJsonResponse(
          {
            'message': 'Already exists',
            'internalStatus': 'USER_EXISTS',
          },
          statusCode: 409,
        ));

        final result = await authService.register(registrationData);

        expect(result, {
          'status': 409,
          'internalStatus': 'USER_EXISTS',
          'message': 'Already exists',
        });
      });

      test('should return error when JSON parsing fails', () async {
        final registrationData = {
          'email': 'test@example.com',
          'password': 'password123',
        };

        when(() => mockHttpClient.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        )).thenAnswer((_) async => http.Response('not-json', 500));

        final result = await authService.register(registrationData);

        expect(result, {
          'status': 500,
          'message': 'Error al parsear respuesta JSON',
        });
      });

      test('should return error when network exception occurs', () async {
        final registrationData = {
          'email': 'test@example.com',
          'password': 'password123',
        };

        when(() => mockHttpClient.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        )).thenThrow(Exception('Network error'));

        final result = await authService.register(registrationData);

        expect(result, {
          'status': 500,
          'message': 'Error de conexión con el servidor',
        });
      });

      test('should return error when response status is not 201', () async {
        final registrationData = {
          'email': 'invalid@example.com',
        };

        when(() => mockHttpClient.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        )).thenAnswer((_) async => createJsonResponse(
          {
            'message': 'Invalid request',
            'internalStatus': 'VALIDATION_ERROR',
          },
          statusCode: 400,
        ));

        final result = await authService.register(registrationData);

        expect(result, {
          'status': 400,
          'internalStatus': 'VALIDATION_ERROR',
          'message': 'Invalid request',
        });
      });

      test('should handle duplicate email registration', () async {
        final registrationData = {
          'email': 'duplicate@example.com',
          'password': 'password123',
        };

        when(() => mockHttpClient.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        )).thenAnswer((_) async => createJsonResponse(
          {
            'message': 'Email already registered',
            'internalStatus': 'DUPLICATE_EMAIL',
          },
          statusCode: 409,
        ));

        final result = await authService.register(registrationData);

        expect(result, {
          'status': 409,
          'internalStatus': 'DUPLICATE_EMAIL',
          'message': 'Email already registered',
        });
      });

      test('should handle invalid email format', () async {
        final registrationData = {
          'email': 'invalid-email',
          'password': 'password123',
        };

        when(() => mockHttpClient.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        )).thenAnswer((_) async => createJsonResponse(
          {
            'message': 'Email inválido',
            'internalStatus': 'INVALID_EMAIL',
          },
          statusCode: 422,
        ));

        final result = await authService.register(registrationData);

        expect(result, {
          'status': 422,
          'internalStatus': 'INVALID_EMAIL',
          'message': 'Email inválido',
        });
      });
    });
  });
}
