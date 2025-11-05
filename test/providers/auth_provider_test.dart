import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sportsmatch_plus/providers/auth_provider.dart';
import 'package:sportsmatch_plus/services/auth_service.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

// Mock classes
class MockAuthService extends Mock implements AuthService {}
class MockSecureStore extends Mock implements SecureStore {}

void main() {
  late MockAuthService mockAuthService;
  late MockSecureStore mockSecureStore;

  setUp(() {
    mockAuthService = MockAuthService();
    mockSecureStore = MockSecureStore();
    // Set up default mock responses for SecureStore to avoid null issues
    when(() => mockSecureStore.getToken()).thenAnswer((_) async => null);
    when(() => mockSecureStore.retrieve()).thenAnswer((_) async => null);
  });

  group('AuthProvider', () {
    group('initialization', () {
      test('should initialize with default values', () async {
        // Create provider after setting up mocks
        final provider = AuthProvider(
          authService: mockAuthService,
          secureStore: mockSecureStore,
        );
        
        // Wait for async initialization to complete
        await Future.delayed(const Duration(milliseconds: 50));
        
        expect(provider.userId, 0);
        expect(provider.token, isNull);
        expect(provider.errorMessage, isNull);
        expect(provider.isLoading, false);
        expect(provider.isAuthenticated, false);
      });

      test('should load auth data from SecureStore on initialization', () async {
        // Set up mocks before creating provider
        when(() => mockSecureStore.getToken()).thenAnswer((_) async => 'test-token');
        when(() => mockSecureStore.retrieve()).thenAnswer((_) async => '123');
        
        // Create provider, which will trigger _loadAuthData()
        final provider = AuthProvider(
          authService: mockAuthService,
          secureStore: mockSecureStore,
        );
        
        // Wait for async initialization to complete
        await Future.delayed(const Duration(milliseconds: 50));
        
        verify(() => mockSecureStore.getToken()).called(1);
        verify(() => mockSecureStore.retrieve()).called(1);
        expect(provider.token, 'test-token');
        expect(provider.userId, 123);
      });
    });

    group('clear', () {
      test('should reset all state to defaults', () async {
        // Create provider and wait for initialization
        final provider = AuthProvider(
          authService: mockAuthService,
          secureStore: mockSecureStore,
        );
        await Future.delayed(const Duration(milliseconds: 50));
        
        provider.clear();
        expect(provider.userId, 0);
        expect(provider.token, isNull);
        expect(provider.errorMessage, isNull);
        expect(provider.isLoading, false);
      });

      test('should notify listeners when cleared', () async {
        // Create provider and wait for initialization
        final provider = AuthProvider(
          authService: mockAuthService,
          secureStore: mockSecureStore,
        );
        await Future.delayed(const Duration(milliseconds: 50));
        
        var notified = false;
        provider.addListener(() {
          notified = true;
        });
        provider.clear();
        expect(notified, true);
      });
    });

    group('register', () {
      test('should return success when registration is successful', () async {
        // Create provider and wait for initialization
        final provider = AuthProvider(
          authService: mockAuthService,
          secureStore: mockSecureStore,
        );
        await Future.delayed(const Duration(milliseconds: 50));
        
        final registrationData = {
          'email': 'test@example.com',
          'password': 'password123',
        };
        
        when(() => mockAuthService.register(registrationData))
            .thenAnswer((_) async => {'ok': true});
        
        final result = await provider.register(registrationData);
        
        expect(result['success'], true);
        expect(provider.isLoading, false);
        expect(provider.errorMessage, isNull);
      });

      test('should set error message when registration fails', () async {
        // Create provider and wait for initialization
        final provider = AuthProvider(
          authService: mockAuthService,
          secureStore: mockSecureStore,
        );
        await Future.delayed(const Duration(milliseconds: 50));
        
        final registrationData = {
          'email': 'test@example.com',
          'password': 'password123',
        };
        
        when(() => mockAuthService.register(registrationData))
            .thenAnswer((_) async => {
              'status': 409,
              'message': 'Email already exists',
              'internalStatus': 'DUPLICATE_EMAIL',
            });
        
        final result = await provider.register(registrationData);
        
        expect(result['success'], false);
        expect(provider.errorMessage, 'Email already exists');
        expect(result['message'], 'Email already exists');
      });

      test('should set loading state during registration', () async {
        // Create provider and wait for initialization
        final provider = AuthProvider(
          authService: mockAuthService,
          secureStore: mockSecureStore,
        );
        await Future.delayed(const Duration(milliseconds: 50));
        
        final registrationData = {
          'email': 'test@example.com',
          'password': 'password123',
        };
        
        when(() => mockAuthService.register(registrationData))
            .thenAnswer((_) async => Future.delayed(
              const Duration(milliseconds: 100),
              () => {'ok': true},
            ));
        
        final future = provider.register(registrationData);
        expect(provider.isLoading, true);
        
        await future;
        expect(provider.isLoading, false);
      });
    });

    group('login', () {
      test('should return true when login is successful', () async {
        // Create provider and wait for initialization
        final provider = AuthProvider(
          authService: mockAuthService,
          secureStore: mockSecureStore,
        );
        await Future.delayed(const Duration(milliseconds: 50));
        
        const email = 'test@example.com';
        const password = 'password123';
        const token = 'test-token-123';
        final userJson = {
          'id': '1',
          'firstName': 'John',
          'lastName': 'Doe',
        };
        
        when(() => mockAuthService.login(email, password))
            .thenAnswer((_) async => {
              'success': true,
              'token': token,
              'user': userJson,
            });
        
        when(() => mockSecureStore.saveTokens(token: token))
            .thenAnswer((_) async => {});
        when(() => mockSecureStore.save('1'))
            .thenAnswer((_) async => {});
        
        final result = await provider.login(email, password);
        
        expect(result, true);
        expect(provider.token, token);
        expect(provider.userId, 1);
        expect(provider.isAuthenticated, true);
        verify(() => mockSecureStore.saveTokens(token: token)).called(1);
        verify(() => mockSecureStore.save('1')).called(1);
      });

      test('should return false when login fails', () async {
        // Create provider and wait for initialization
        final provider = AuthProvider(
          authService: mockAuthService,
          secureStore: mockSecureStore,
        );
        await Future.delayed(const Duration(milliseconds: 50));
        
        const email = 'test@example.com';
        const password = 'wrongpassword';
        
        when(() => mockAuthService.login(email, password))
            .thenAnswer((_) async => {
              'success': false,
              'error': 'EMAIL_NOT_FOUND',
            });
        
        final result = await provider.login(email, password);
        
        expect(result, false);
        expect(provider.errorMessage, 'El email no se encuentra registrado');
        expect(provider.isAuthenticated, false);
      });

      test('should parse error codes correctly', () async {
        // Create provider and wait for initialization
        final provider = AuthProvider(
          authService: mockAuthService,
          secureStore: mockSecureStore,
        );
        await Future.delayed(const Duration(milliseconds: 50));
        
        const email = 'test@example.com';
        const password = 'password';
        
        when(() => mockAuthService.login(email, password))
            .thenAnswer((_) async => {
              'success': false,
              'error': 'TOKEN_NOT_FOUND',
            });
        
        await provider.login(email, password);
        expect(provider.errorMessage, 'Error en el servidor. Intenta más tarde.');
        
        when(() => mockAuthService.login(email, password))
            .thenAnswer((_) async => {
              'success': false,
              'error': 'NETWORK_ERROR',
            });
        
        await provider.login(email, password);
        expect(provider.errorMessage, 'Error de conexión con el servidor');
      });
    });

    group('logout', () {
      test('should clear SecureStore on logout', () async {
        // Create provider and wait for initialization
        final provider = AuthProvider(
          authService: mockAuthService,
          secureStore: mockSecureStore,
        );
        await Future.delayed(const Duration(milliseconds: 50));
        
        when(() => mockSecureStore.clear()).thenAnswer((_) async => {});
        when(() => mockSecureStore.delete()).thenAnswer((_) async => {});
        
        // BuildContext is required but not used in logout method
        await provider.logout(MockBuildContext());
        
        verify(() => mockSecureStore.clear()).called(1);
        verify(() => mockSecureStore.delete()).called(1);
      });
    });

    group('isAuthenticated', () {
      test('should return false when token is null', () async {
        // Create provider and wait for initialization
        final provider = AuthProvider(
          authService: mockAuthService,
          secureStore: mockSecureStore,
        );
        await Future.delayed(const Duration(milliseconds: 50));
        
        expect(provider.isAuthenticated, false);
      });

      test('should return true when both token and userId are set', () async {
        // Create provider and wait for initialization
        final provider = AuthProvider(
          authService: mockAuthService,
          secureStore: mockSecureStore,
        );
        await Future.delayed(const Duration(milliseconds: 50));
        
        // Set up login to test authentication
        const email = 'test@example.com';
        const password = 'password';
        const token = 'test-token';
        final userJson = {'id': '1'};
        
        when(() => mockAuthService.login(email, password))
            .thenAnswer((_) async => {
              'success': true,
              'token': token,
              'user': userJson,
            });
        when(() => mockSecureStore.saveTokens(token: token))
            .thenAnswer((_) async => {});
        when(() => mockSecureStore.save('1'))
            .thenAnswer((_) async => {});
        
        await provider.login(email, password);
        expect(provider.isAuthenticated, true);
      });
    });
  });
}

// Mock BuildContext for logout test
class MockBuildContext extends Mock implements BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
