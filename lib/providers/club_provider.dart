import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/club.dart';
import 'package:sportsmatch_plus/services/club_service.dart';

class ClubProvider extends ChangeNotifier {
  final ClubService _clubService;

  ClubProvider({ClubService? clubService})
      : _clubService = clubService ?? ClubService();

  Club? _club;
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  Club? get club => _club;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  Future<void> loadClubById(int clubId) async {
    if (_disposed) return;

    _setLoading(true);
    _errorMessage = null;

    try {
      final club = await _clubService.fetchClubById(clubId);

      if (_disposed) return;

      if (club == null) {
        _errorMessage = 'No se pudo cargar la información del club';
      }

      _club = club;
    } catch (e) {
      if (!_disposed) {
        _errorMessage = 'Error al cargar el club: $e';
      }
    } finally {
      if (!_disposed) _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    if (_disposed) return;
    _isLoading = loading;
    notifyListeners();
  }

  void clearClub() {
    if (_disposed) return;
    _club = null;
    _errorMessage = null;
    notifyListeners();
  }
}
