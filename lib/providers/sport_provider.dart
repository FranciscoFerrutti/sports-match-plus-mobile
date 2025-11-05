import 'package:flutter/cupertino.dart';
import 'package:sportsmatch_plus/models/sport.dart';
import 'package:sportsmatch_plus/services/sport_service.dart';

class SportProvider with ChangeNotifier {
  final SportService _sportService;

  SportProvider({SportService? sportService})
      : _sportService = sportService ?? SportService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Sport> _sports = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Sport> get sports => _sports;

  Future<void> loadSports() async {
    _isLoading = true;
    _errorMessage = null;
    _sports = [];
    notifyListeners();

    try {
      _sports = await _sportService.fetchSports();
    } catch (e) {
      _errorMessage = 'Error loading sports data';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}