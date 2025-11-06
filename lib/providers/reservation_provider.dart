import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/reservation.dart';
import 'package:sportsmatch_plus/services/reservation_service.dart';

/// Manages reservations for an event: loading, creating and cancelling.
/// Wraps [ReservationService] and exposes loading/error state via [ChangeNotifier].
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

  /// Resets provider state and notifies listeners.
  void clear() {
    _isLoading = false;
    _errorMessage = null;
    _reservations = [];
    _disposed = false;
    notifyListeners();
  }

  /// Marks provider as disposed and calls super.dispose().
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// Safely notifies listeners only when not disposed.
  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  /// Loads all reservations associated with an event by [eventId].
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

  /// Creates a new reservation for an event.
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

  /// Cancels an existing reservation and refreshes the list for [eventId].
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
