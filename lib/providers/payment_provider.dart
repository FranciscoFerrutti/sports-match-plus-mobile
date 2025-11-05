import 'package:flutter/cupertino.dart';
import 'package:sportsmatch_plus/services/payment_service.dart';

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
