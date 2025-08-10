import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/user.dart';
import 'package:sportsmatch_plus/services/user_service.dart';

class UserProvider with ChangeNotifier {
  final UserService _userService = UserService();

  bool _isLoading = false;
  String? _errorMessage;
  User? _user;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  User? get user => _user;

  Future<void> loadUser(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    _user = null;
    notifyListeners();

    try {
      Map<String, dynamic> maybeUserProfile = await _userService.fetchUserProfile(userId);
      _user = User.fromJson(maybeUserProfile);
    } catch (e) {
      _errorMessage = 'Error loading user data';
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


}
