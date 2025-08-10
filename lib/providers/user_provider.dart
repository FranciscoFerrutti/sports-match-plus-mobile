import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/user.dart';
import 'package:sportsmatch_plus/services/user_service.dart';

class UserProvider with ChangeNotifier {
  final UserService _userService = UserService();

  String _username = '';
  String _email = '';

  String get username => _username;
  String get email => _email;

  // TODO: Method to update user profile

}
