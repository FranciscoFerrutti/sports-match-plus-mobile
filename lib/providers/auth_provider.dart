import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/services/auth_service.dart';
import 'package:sportsmatch_plus/stores/secure_store.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService;
  final SecureStore _secureStore;

  bool _isLoading = false;
  String? _errorMessage;
  int _userId = 0;
  String? _token;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get userId => _userId;
  String? get token => _token;

  bool get isAuthenticated => _token != null && _userId != 0;

  AuthProvider({
    AuthService? authService,
    SecureStore? secureStore,
  })  : _authService = authService ?? AuthService(),
        _secureStore = secureStore ?? SecureStore() {
    _loadAuthData();
  }

  void clear() {
    _userId = 0;
    _token = null;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadAuthData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final maybeToken = await _secureStore.getToken();
      final maybeUserId = await _secureStore.retrieve();

      if (maybeToken != null && maybeUserId != null) {
        _token = maybeToken;
        _userId = int.tryParse(maybeUserId) ?? 0;
      } else {
        _token = null;
        _userId = 0;
      }

    } catch (e) {
      _errorMessage = 'Error loading authentication data';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await _authService.register(data);

    _isLoading = false;

    if (res['ok'] == true) {
      notifyListeners();
      return {'success': true};
    } else {
      _errorMessage = res['message'];
      notifyListeners();
      return {
        'success': false,
        'internalStatus': res['internalStatus'],
        'message': res['message'],
      };
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await _authService.login(email, password);

    _isLoading = false;

    if (res['success'] == true) {
      _token = res['token'];
      _userId = int.tryParse(res['user']['id']) ?? 0;

      // Save to SecureStore
      await _secureStore.saveTokens(token: _token!);
      await _secureStore.save(_userId.toString());

      notifyListeners();
      return true;
    } else {
      _errorMessage = _parseError(res['error']);
      notifyListeners();
      return false;
    }
  }

  Future<void> logout(BuildContext context) async {
    _isLoading = true;

    // Clear SecureStore
    await _secureStore.clear();
    await _secureStore.delete();

    _isLoading = false;

    notifyListeners();
  }

  String? _parseError(String? error) {
    switch (error) {
      case 'EMAIL_NOT_FOUND':
        return 'El email no se encuentra registrado';
      case 'TOKEN_NOT_FOUND':
        return 'Error en el servidor. Intenta más tarde.';
      case 'NETWORK_ERROR':
        return 'Error de conexión con el servidor';
      default:
        return 'Email o contraseña incorrectos';
    }
  }



}