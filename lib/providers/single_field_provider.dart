import 'package:flutter/cupertino.dart';
import 'package:logging/logging.dart';
import 'package:sportsmatch_plus/models/field.dart';
import 'package:sportsmatch_plus/services/field_service.dart';

/// Loads a single [Field] by id and exposes it with loading/error state.
class SingleFieldProvider with ChangeNotifier {
  final Logger _logger = Logger('SingleFieldProvider');
  final FieldService _fieldService;

  SingleFieldProvider({FieldService? fieldService})
      : _fieldService = fieldService ?? FieldService();

  bool _isLoading = false;
  String? _errorMessage;
  Field? _field;
  bool _hasLoaded = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Field? get field => _field;
  bool get hasLoaded => _hasLoaded;

  /// Loads field details for the given [fieldId].
  Future<void> loadField(int fieldId) async {
    _logger.info('Fetching field with id $fieldId');

    _isLoading = true;
    _errorMessage = null;
    _hasLoaded = false;
    notifyListeners();

    try {
      final field = await _fieldService.getField(fieldId);

      _field = field;
      _hasLoaded = true;
      _logger.info('Field obtenido correctamente: ${field.name}');
    } catch (e, stacktrace) {
      _errorMessage = 'Error al obtener el campo';
      _logger.severe('Error al obtener field $fieldId: $e', e, stacktrace);
      rethrow; // Propaga el error para que la UI decida qué hacer
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
