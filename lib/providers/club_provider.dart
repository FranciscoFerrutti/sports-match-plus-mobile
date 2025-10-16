import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/club.dart';
import 'package:sportsmatch_plus/services/club_service.dart';

class ClubProvider extends ChangeNotifier {
  final ClubService _clubService = ClubService();
  
  Club? _club;
  bool _isLoading = false;
  String? _errorMessage;

  Club? get club => _club;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadClubById(int clubId) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _club = await _clubService.fetchClubById(clubId);
      if (_club == null) {
        _errorMessage = 'No se pudo cargar la información del club';
      }
    } catch (e) {
      _errorMessage = 'Error al cargar el club: $e';
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearClub() {
    _club = null;
    _errorMessage = null;
    notifyListeners();
  }
}
