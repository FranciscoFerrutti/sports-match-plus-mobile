import 'package:flutter/cupertino.dart';
import 'package:sportsmatch_plus/services/payment_service.dart';

/// Handles payment intent creation and exposes the MercadoPago init point.
/// Wraps [PaymentService] and provides loading/error state via [ChangeNotifier].
class PaymentProvider with ChangeNotifier {
  final PaymentService _paymentService;

  PaymentProvider({PaymentService? paymentService})
      : _paymentService = paymentService ?? PaymentService();

  bool _isLoading = false;
  String? _errorMessage;
  Uri? _initPoint;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Uri? get initPoint => _initPoint;

  /// Creates a payment for the given [reservationId].
  /// Returns the `init_point` URL as [Uri] when successful.
  Future<Uri?> createPayment(String reservationId) async {
    _isLoading = true;
    _errorMessage = null;
    _initPoint = null;
    notifyListeners();

    try {
      _initPoint = await _paymentService.createPayment(reservationId);
      return initPoint;
    } catch (e) {
      _errorMessage = 'Error loading sports data';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
