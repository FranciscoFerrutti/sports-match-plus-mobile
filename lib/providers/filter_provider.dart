import 'package:flutter/material.dart';

class FilterProvider with ChangeNotifier {
  String? _location;
  String? _level;
  String? _date;
  String? _timeSlot;
  bool _showOnlyClubs = false;

  void clear() {
    _location = null;
    _level = null;
    _date = null;
    _timeSlot = null;
    _showOnlyClubs = false;
    notifyListeners();
  }

  Map<String, dynamic> get selectedFilters => {
    'location': _location,
    'level': _level,
    'date': _date,
    'timeSlot': _timeSlot,
    'showOnlyClubs': _showOnlyClubs,
  };

  void updateFilters({
    String? location,
    String? level,
    String? date,
    String? timeSlot,
    bool? showOnlyClubs,
  }) {
    _location = location ?? _location;
    _level = level ?? _level;
    _date = date ?? _date;
    _timeSlot = timeSlot ?? _timeSlot;
    if (showOnlyClubs != null) _showOnlyClubs = showOnlyClubs;
    notifyListeners();
  }
}