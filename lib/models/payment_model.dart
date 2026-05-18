class PaymentModel {
  final String? id;
  final String? paymentCode;
  final String? bookingId;
  final String? bookingCode;
  final String? userId;
  final String? userName;
  final double amount;
  final String method;
  final String status;
  final String? proofOfPayment;
  final String? bankName;
  final String? accountNumber;
  final String? accountName;
  final String? transactionId;
  final DateTime? paidAt;

  const PaymentModel({
    this.id,
    this.paymentCode,
    this.bookingId,
    this.bookingCode,
    this.userId,
    this.userName,
    this.amount = 0,
    this.method = 'transfer_bank',
    this.status = 'pending',
    this.proofOfPayment,
    this.bankName,
    this.accountNumber,
    this.accountName,
    this.transactionId,
    this.paidAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    final booking = json['booking'];
    final user = json['user'];

    return PaymentModel(
      id: json['_id'] as String? ?? json['id'] as String?,
      paymentCode: json['paymentCode'] as String?,
      bookingId: _idFrom(booking),
      bookingCode: _bookingCodeFrom(booking),
      userId: _idFrom(user),
      userName: _nameFrom(user),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      method: json['method'] as String? ?? 'transfer_bank',
      status: json['status'] as String? ?? 'pending',
      proofOfPayment: json['proofOfPayment'] as String?,
      bankName: json['bankName'] as String?,
      accountNumber: json['accountNumber'] as String?,
      accountName: json['accountName'] as String?,
      transactionId: json['transactionId'] as String?,
      paidAt: json['paidAt'] is String
          ? DateTime.tryParse(json['paidAt'] as String)
          : null,
    );
  }

  static String? _idFrom(dynamic value) {
    if (value is String) return value;
    if (value is Map<String, dynamic>) {
      return value['_id'] as String? ?? value['id'] as String?;
    }
    return null;
  }

  static String? _nameFrom(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value['name'] as String? ?? value['email'] as String?;
    }
    return null;
  }

  static String? _bookingCodeFrom(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value['bookingCode'] as String?;
    }
    return null;
  }
}
