/// SecureStore class for managing user authentication and token storage.
/// This class uses Flutter Secure Storage to securely store user data and tokens.
/// Source: https://pub.dev/documentation/flutter_auth_provider/latest/
library;

import 'dart:convert';
import 'package:flutter_auth_provider/flutter_auth_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sportsmatch_plus/models/user.dart';

const String userIdKey = 'id';
const String tokenKey = 'token';
const String refreshTokenKey = 'refreshToken';


class SecureStore implements AuthStore<int>, TokenStore {
  static final SecureStore _instance = const SecureStore._();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  const SecureStore._();

  factory SecureStore() => _instance;

  @override
  Future<void> delete() async {
    await _storage.delete(key: userIdKey);
  }

  @override
  Future<int?> retrieve() async {
    final userId = await _storage.read(key: userIdKey);
    if (userId != null && userId.isNotEmpty) {
      return int.tryParse(userId);
    }
    return null;
  }

  @override
  Future<void> save(int userId) async {
    await _storage.write(key: userIdKey, value: userId.toString());
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: tokenKey);
    await _storage.delete(key: refreshTokenKey);
  }

  @override
  Future<String?> getRefreshToken() async {
    return _storage.read(key: refreshTokenKey);
  }

  @override
  Future<String?> getToken() async {
    return _storage.read(key: tokenKey);
  }

  @override
  Future<void> saveTokens({required String token, String? refreshToken}) async {
    await _storage.write(key: tokenKey, value: token);
    if (refreshToken != null) {
      await _storage.write(key: refreshTokenKey, value: refreshToken);
    }
  }
}
