class PaymentInfo {
  final bool isPaid;
  final String? paymentDate;
  final double? paymentAmount;
  final bool isRefunded;
  final String? refundDate;
  final double? refundAmount;

  PaymentInfo({
    required this.isPaid,
    this.paymentDate,
    this.paymentAmount,
    required this.isRefunded,
    this.refundDate,
    this.refundAmount,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) {
    try {
      final isPaid = json['isPaid'] ?? false;
      final paymentDate = json['paymentDate'];
      final paymentAmount = json['paymentAmount'] != null
        ? double.tryParse(json['paymentAmount'].toString()) 
        : null;
      final isRefunded = json['isRefunded'] ?? false;
      final refundDate = json['refundDate'];
      final refundAmount = json['refundAmount'] != null
        ? double.tryParse(json['refundAmount'].toString()) 
        : null;

      
      return PaymentInfo(
        isPaid: isPaid,
        paymentDate: paymentDate,
        paymentAmount: paymentAmount,
        isRefunded: isRefunded,
        refundDate: refundDate,
        refundAmount: refundAmount,
      );
    } catch (e) {
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'isPaid': isPaid,
      if (paymentDate != null) 'paymentDate': paymentDate,
      if (paymentAmount != null) 'paymentAmount': paymentAmount,
      'isRefunded': isRefunded,
      if (refundDate != null) 'refundDate': refundDate,
      if (refundAmount != null) 'refundAmount': refundAmount,
    };
  }
}
