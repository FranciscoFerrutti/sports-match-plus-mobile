import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/services/field_service.dart';

class FieldsProvider with ChangeNotifier {
  final Logger _logger = Logger('FieldsProvider');
  final FieldService _fieldService = FieldService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Field> _availableFields = [];
  bool _hasLoaded = false; // 🔑 CLAVE: Evitar loop infinito

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Field> get availableFields => List.unmodifiable(_availableFields);
  bool get hasLoaded => _hasLoaded; // 🔑 CLAVE: Saber si ya cargó

  Future<void> loadAvailableFields({
    required String date,
    required String time,
    String? location,
    String? sport,
  }) async {
    _logger.info('🔄 Loading available fields...');
    _logger.info('📅 Date: $date, Time: $time, Location: $location, Sport: $sport');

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

      _logger.info('✅ Loaded ${fields.length} available fields');
      _availableFields = fields;
      _hasLoaded = true; // 🔑 Marcar como cargado

    } catch (e, stackTrace) {
      _logger.severe('❌ Error loading available fields: $e');
      _logger.severe('📍 Stack trace: $stackTrace');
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