import 'package:flutter/material.dart';
import 'package:sportsmatch_plus/models/reservation.dart';
import 'package:sportsmatch_plus/services/reservation_service.dart';

class ReservationProvider with ChangeNotifier {
  final ReservationService _reservationService = ReservationService();

  bool _isLoading = false;
  String? _errorMessage;
  List<Reservation> _reservations = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Reservation> get reservations => _reservations;

  /// Carga todas las reservas asociadas a un evento
  Future<void> loadReservationsByEvent(String eventId) async {
    _isLoading = true;
    _errorMessage = null;
    _reservations = [];
    notifyListeners();

    try {
      _reservations = await _reservationService.fetchReservationsByEvent(eventId);
    } catch (e) {
      _errorMessage = 'Error cargando reservas';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Crea una nueva reserva para un evento
  Future<bool> createReservation({
    required String eventId,
    required String fieldId,
    required String slotId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _reservationService.createReservation(
        eventId: eventId,
        fieldId: fieldId,
        slotId: slotId,
      );
      if (success) {
        // refresca la lista de reservas de ese evento
        await loadReservationsByEvent(eventId);
      }
      return success;
    } catch (e) {
      _errorMessage = 'Error creando la reserva';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cancela una reserva existente
  Future<bool> cancelReservation({
    required String eventId,
    required String reservationId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await _reservationService.cancelReservation(reservationId);
      if (success) {
        // refresca la lista de reservas del evento
        await loadReservationsByEvent(eventId);
      }
      return success;
    } catch (e) {
      _errorMessage = 'Error cancelando la reserva';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
