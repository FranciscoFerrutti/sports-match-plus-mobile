
import 'package:flutter/cupertino.dart';

class LocationListProvider with ChangeNotifier {
  final List<String> _locations = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<String> get locations => _locations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadLocations() async {
    _isLoading = true;
    _errorMessage = null;
    _locations.clear();
    notifyListeners();

    try {

    } catch (e) {
      _errorMessage = 'Error loading locations';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}
