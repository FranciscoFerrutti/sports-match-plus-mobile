import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/user.dart';
import 'package:sportsmatch_plus/services/user_service.dart';

class UserProvider with ChangeNotifier {
  final UserService _userService;

  UserProvider({UserService? userService})
      : _userService = userService ?? UserService();

  bool _isLoading = false;
  String? _errorMessage;
  User? _user;
  String? _userImageBase64;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  User? get user => _user;
  String? get userImageBase64 => _userImageBase64;

  void clear() {
    _user = null;
    _userImageBase64 = null;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadUserImage(String userId) async {
    try {
      final imageData = await _userService.fetchUserImage(userId);
      _userImageBase64 = imageData;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error loading user image';
      notifyListeners();
    }
  }

  Future<String?> fetchUserImage(String userId) async {
    try {
      final imageData = await _userService.fetchUserImage(userId);
      return imageData;
    } catch (e) {
      _errorMessage = 'Error loading user image';
    }
    return null;
  }

  Future<void> loadUser(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    _user = null;
    notifyListeners();

    try {
      Map<String, dynamic> maybeUserProfile = await _userService.fetchUserProfile(userId);
      _user = User.fromJson(maybeUserProfile);
      await loadUserImage(userId);
    } catch (e) {
      _errorMessage = 'Error loading user data';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateUserImage(String userId, File imageFile) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _userService.uploadUserImage(userId, imageFile);
      return success;
    } catch (e) {
      _errorMessage = 'Error uploading profile image';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // now the update profile method

  Future<bool> updateUserProfile(String userId, Map<String, dynamic> userData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      bool success = await _userService.updateUser(userId, userData);
      if (success) {
        await loadUser(userId); // Reload user data after update
      }
      return success;
    } catch (e) {
      _errorMessage = 'Error updating user profile';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> rateUser(String eventId, double rating, String participantId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _userService.rateUser(eventId, rating, participantId);
      return success;
    } catch (e) {
      _errorMessage = 'Error rating user';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


}
