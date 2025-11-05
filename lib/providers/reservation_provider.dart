import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/reservation.dart';
import 'package:sportsmatch_plus/services/reservation_service.dart';

class ReservationProvider with ChangeNotifier {
  final ReservationService _reservationService;

  ReservationProvider({ReservationService? reservationService})
      : _reservationService = reservationService ?? ReservationService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Reservation> _reservations = [];
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Reservation> get reservations => _reservations;

  void clear() {
    _isLoading = false;
    _errorMessage = null;
    _reservations = [];
    _disposed = false;
    notifyListeners();
  }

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

  /// Carga todas las reservas asociadas a un evento
  Future<void> loadReservationsByEvent(String eventId) async {
    if (_disposed) return;

    _isLoading = true;
    _errorMessage = null;
    _reservations = [];
    notifyListeners();

    try {
      _reservations = await _reservationService.fetchReservationsByEvent(eventId);
    } catch (e) {
      _errorMessage = 'Error cargando reservas';
    } finally {
      if (!_disposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Crea una nueva reserva para un evento
  Future<bool> createReservation({
    required int eventId,
    required int fieldId,
    required List<int> slotIds,
  }) async {
    if (_disposed) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _reservationService.createReservation(
        eventId: eventId,
        fieldId: fieldId,
        slotIds: slotIds,
      );
      if (success && !_disposed) {
        // refresca la lista de reservas de ese evento
        await loadReservationsByEvent(eventId.toString());
      }
      return success;
    } catch (e) {
      if (!_disposed) {
        _errorMessage = 'Error creando la reserva';
      }
      return false;
    } finally {
      if (!_disposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Cancela una reserva existente
  Future<bool> cancelReservation({
    required String eventId,
    required String reservationId,
  }) async {
    if (_disposed) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _reservationService.cancelReservation(reservationId);
      if (success && !_disposed) {
        // refresca la lista de reservas del evento
        await loadReservationsByEvent(eventId);
      }
      return success;
    } catch (e) {
      if (!_disposed) {
        _errorMessage = 'Error cancelando la reserva';
      }
      return false;
    } finally {
      if (!_disposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }
}
