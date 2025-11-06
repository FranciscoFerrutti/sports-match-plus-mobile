// lib/providers/fields_provider.dart
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

import '../models/field.dart';
import '../models/club.dart';
import '../services/field_service.dart';
import '../services/club_service.dart';

/// Loads available fields for a given date/time and enriches them with club data.
///
/// Coordinates [FieldService] and [ClubService] to produce a list of
/// available [Field]s and exposes reactive state via [ChangeNotifier].
class FieldsProvider with ChangeNotifier {
  final Logger _logger = Logger('FieldsProvider');
  final FieldService _fieldService;
  final ClubService _clubService;

  FieldsProvider({
    FieldService? fieldService,
    ClubService? clubService,
  })  : _fieldService = fieldService ?? FieldService(),
        _clubService = clubService ?? ClubService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Field> _availableFields = [];
  bool _hasLoaded = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Field> get availableFields => List.unmodifiable(_availableFields);
  bool get hasLoaded => _hasLoaded;

  /// Resets provider state and notifies listeners.
  void clear() {
    _isLoading = false;
    _errorMessage = null;
    _availableFields = [];
    _hasLoaded = false;
    notifyListeners();
  }

  /// Loads available fields for the provided filters.
  ///
  /// Required: [date] (YYYY-MM-DD) and [time] (HH:mm).
  /// Optional: [durationMinutes], [location], [sport].
  ///
  /// Populates [availableFields] and toggles [isLoading]/[errorMessage].
  Future<void> loadAvailableFields({
    required String date,
    required String time,
    int? durationMinutes,
    String? location,
    String? sport,
  }) async {
    _logger.info('🔄 Loading available fields...');
    _logger.info('📅 Date: $date, Time: $time, Location: $location, Sport: $sport');

    _isLoading = true;
    _errorMessage = null;
    _availableFields = [];
    _hasLoaded = false;
    notifyListeners();

    try {
      // 1. Obtener fields
      final fields = await _fieldService.getAvailableFields(
        date: date,
        time: time,
        location: location,
        sport: sport,
      );

      // 2. Obtener clubs en batch
      final clubs = await _clubService.fetchClubs();
      final Map<int, Club> clubMap = {
        for (var c in clubs) c.id: c,
      };

      // 3. Enriquecer cada field con su club correspondiente
      final List<Field> enrichedFields = fields.map((field) {
        if (clubMap.containsKey(field.clubId)) {
          return field.copyWith(club: clubMap[field.clubId]);
        }
        return field;
      }).toList();

      // 4. Asignar directamente los fields disponibles (el endpoint ya filtra por disponibilidad)
      _availableFields = enrichedFields;
      _logger.info('✅ Loaded ${_availableFields.length} fields with availability for $date');
      _hasLoaded = true;
    } catch (e, stackTrace) {
      _logger.severe('❌ Error loading available fields: $e');
      _logger.severe('📍 Stack trace: $stackTrace');
      _errorMessage = 'Error cargando canchas disponibles: ${e.toString()}';
      _hasLoaded = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clears current available fields and related flags.
  void clearFields() {
    _availableFields = [];
    _errorMessage = null;
    _hasLoaded = false;
    notifyListeners();
  }
}
