/// Storage utilities for persisting authentication identifiers and tokens.
///
/// Uses `flutter_secure_storage` under the hood to securely persist the
/// current user id and auth tokens across app launches. Implements
/// [AuthStore] and [TokenStore] from `flutter_auth_provider`.
library;

import 'dart:convert';
import 'package:flutter_auth_provider/flutter_auth_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sportsmatch_plus/models/user.dart';

/// Secure storage key for the authenticated user's id.
const String userIdKey = 'id';
/// Secure storage key for the access token.
const String tokenKey = 'token';
/// Secure storage key for the refresh token.
const String refreshTokenKey = 'refreshToken';


/// Singleton secure store implementation for user id and tokens.
///
/// Persists values using [FlutterSecureStorage]. All methods are asynchronous.
class SecureStore implements AuthStore<String>, TokenStore {
  static final SecureStore _instance = const SecureStore._();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  const SecureStore._();

  /// Returns the singleton instance.
  factory SecureStore() => _instance;

  @override
  /// Deletes the stored user id.
  Future<void> delete() async {
    await _storage.delete(key: userIdKey);
  }

  @override
  /// Retrieves the stored user id, or null if not present.
  Future<String?> retrieve() async {
    final userId = await _storage.read(key: userIdKey);
    if (userId != null && userId.isNotEmpty) {
      return userId;
    }
    return null;
  }

  @override
  /// Saves the provided [userId] as the current authenticated user id.
  Future<void> save(String userId) async {
    await _storage.write(key: userIdKey, value: userId.toString());
  }

  @override
  /// Clears stored access and refresh tokens.
  Future<void> clear() async {
    await _storage.delete(key: tokenKey);
    await _storage.delete(key: refreshTokenKey);
  }

  @override
  /// Reads the refresh token if available.
  Future<String?> getRefreshToken() async {
    return _storage.read(key: refreshTokenKey);
  }

  @override
  /// Reads the access token if available.
  Future<String?> getToken() async {
    return _storage.read(key: tokenKey);
  }

  @override
  /// Saves the access [token] and optional [refreshToken].
  Future<void> saveTokens({required String token, String? refreshToken}) async {
    await _storage.write(key: tokenKey, value: token);
    if (refreshToken != null) {
      await _storage.write(key: refreshTokenKey, value: refreshToken);
    }
  }
}
