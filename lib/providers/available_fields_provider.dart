import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/RawField.dart';
import 'package:sportsmatch_plus/services/field_service.dart';

class AvailableFieldsProvider with ChangeNotifier {
  final FieldService _fieldService = FieldService();

  bool _isLoading = false;
  String? _errorMessage;
  List<RawField> _availableFields = [];
  bool _hasLoaded = false; // 🔑 CLAVE: Evitar loop infinito

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<RawField> get availableFields => List.unmodifiable(_availableFields);
  bool get hasLoaded => _hasLoaded; // 🔑 CLAVE: Saber si ya cargó

  Future<void> loadAvailableFields({
    required String date,
    required String time,
    String? location,
    String? sport,
  }) async {
    print('🔄 Loading available fields...');
    print('📅 Date: $date, Time: $time, Location: $location, Sport: $sport');

    _isLoading = true;
    _errorMessage = null;
    _availableFields = [];
    _hasLoaded = false; // Reset loaded state
    notifyListeners();

    try {
      final fields = await _fieldService.getAvailableFields(
        date: date,
        time: time,
        location: location,
        sport: sport,
      );

      print('✅ Loaded ${fields.length} available fields');
      _availableFields = fields;
      _hasLoaded = true; // 🔑 Marcar como cargado

    } catch (e, stackTrace) {
      print('❌ Error loading available fields: $e');
      print('📍 Stack trace: $stackTrace');
      _errorMessage = 'Error cargando canchas disponibles: ${e.toString()}';
      _hasLoaded = true; // 🔑 Marcar como cargado aunque haya error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearFields() {
    _availableFields = [];
    _errorMessage = null;
    _hasLoaded = false;
    notifyListeners();
  }
}