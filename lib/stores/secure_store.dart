/// SecureStore class for managing user authentication and token storage.
/// This class uses Flutter Secure Storage to securely store user data and tokens.
/// Source: https://pub.dev/documentation/flutter_auth_provider/latest/
library;

import 'dart:convert';
import 'package:flutter_auth_provider/flutter_auth_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sportsmatch_plus/models/user.dart';

const String idKey = 'id';
const String firstNameKey = 'firstName';
const String lastNameKey = 'lastName';
const String emailKey = 'email';
const String phoneNumberKey = 'phoneNumber';
const String countryKey = 'country';
const String birthDateKey = 'birthDate';
const String ratingKey = 'rating';
const String matchesPlayedKey = 'matchesPlayed';
const String sportsKey = 'sports';
const String locationsKey = 'locations';
const String profileImageUrlKey = 'profileImageUrl';
const String tokenKey = 'token';
const String refreshTokenKey = 'refreshToken';


class SecureStore implements AuthStore<User>, TokenStore {
  static final SecureStore _instance = const SecureStore._();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  const SecureStore._();

  factory SecureStore() => _instance;

  @override
  Future<void> delete() async {
    await _storage.delete(key: idKey);
    await _storage.delete(key: firstNameKey);
    await _storage.delete(key: lastNameKey);
    await _storage.delete(key: emailKey);
    await _storage.delete(key: phoneNumberKey);
    await _storage.delete(key: countryKey);
    await _storage.delete(key: birthDateKey);
    await _storage.delete(key: ratingKey);
    await _storage.delete(key: matchesPlayedKey);
    await _storage.delete(key: sportsKey);
    await _storage.delete(key: locationsKey);
    await _storage.delete(key: profileImageUrlKey);
  }

  @override
  Future<User?> retrieve() async {
    final id = await _storage.read(key: idKey);
    final firstName = await _storage.read(key: firstNameKey);
    final lastName = await _storage.read(key: lastNameKey);
    final email = await _storage.read(key: emailKey);
    final phoneNumber = await _storage.read(key: phoneNumberKey);
    final country = await _storage.read(key: countryKey);
    final birthDate = await _storage.read(key: birthDateKey);
    final rating = await _storage.read(key: ratingKey);
    final matchesPlayed = await _storage.read(key: matchesPlayedKey);
    final sports = await _storage.read(key: sportsKey);
    final locations = await _storage.read(key: locationsKey);
    final profileImageUrl = await _storage.read(key: profileImageUrlKey);
    if (id != null && firstName != null && lastName != null && email != null &&
        phoneNumber != null && country != null && birthDate != null && rating != null && matchesPlayed != null) {
      return User(
        id: id,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phoneNumber: phoneNumber,
        country: country,
        birthDate: birthDate,
        rating: Map<String, dynamic>.from(jsonDecode(rating)),
        matchesPlayed: int.tryParse(matchesPlayed) ?? 0,
        sports: sports != null ? List<String>.from(sports.split(',')) : [],
        locations: locations != null ? List<String>.from(locations.split(',')) : [],
        profileImageUrl: profileImageUrl,
      );
    }
    return null;
  }

  @override
  Future<void> save(User user) async {
    await _storage.write(key: idKey, value: user.id);
    await _storage.write(key: firstNameKey, value: user.firstName);
    await _storage.write(key: lastNameKey, value: user.lastName);
    await _storage.write(key: emailKey, value: user.email);
    await _storage.write(key: phoneNumberKey, value: user.phoneNumber);
    await _storage.write(key: countryKey, value: user.country);
    await _storage.write(key: birthDateKey, value: user.birthDate);
    await _storage.write(key: ratingKey, value: jsonEncode(user.rating));
    await _storage.write(key: matchesPlayedKey, value: user.matchesPlayed.toString());
    await _storage.write(key: sportsKey, value: user.sports.join(','));
    await _storage.write(key: locationsKey, value: user.locations.join(','));
    if (user.profileImageUrl != null) {
      await _storage.write(key: profileImageUrlKey, value: user.profileImageUrl);
    } else {
      await _storage.delete(key: profileImageUrlKey);
    }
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
