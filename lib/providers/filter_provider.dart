import 'package:flutter/material.dart';

/// Holds UI-selected filters for event/field searches and notifies listeners
/// when they change.
class FilterProvider with ChangeNotifier {
  String? _location;
  String? _level;
  String? _date;
  String? _timeSlot;
  bool _showOnlyClubs = false;

  /// Clears all selected filters and notifies listeners.
  void clear() {
    _location = null;
    _level = null;
    _date = null;
    _timeSlot = null;
    _showOnlyClubs = false;
    notifyListeners();
  }

  /// Returns a snapshot of the currently selected filters as a Map.
  Map<String, dynamic> get selectedFilters => {
    'location': _location,
    'level': _level,
    'date': _date,
    'timeSlot': _timeSlot,
    'showOnlyClubs': _showOnlyClubs,
  };

  /// Updates one or more filters. Only non-null params are applied.
  /// Notifies listeners after changes.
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
