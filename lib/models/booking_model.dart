import 'package:paa_modul6/models/car_model.dart';

class BookingModel {
  final String? id;
  final String? bookingCode;
  final String? userId;
  final String? userName;
  final String? carId;
  final String carName;
  final DateTime? startDate;
  final DateTime? endDate;
  final int duration;
  final double totalPrice;
  final String status;
  final String pickupLocation;
  final String returnLocation;
  final String? notes;
  final String paymentStatus;

  const BookingModel({
    this.id,
    this.bookingCode,
    this.userId,
    this.userName,
    this.carId,
    this.carName = '-',
    this.startDate,
    this.endDate,
    this.duration = 0,
    this.totalPrice = 0,
    this.status = 'pending',
    this.pickupLocation = '',
    this.returnLocation = '',
    this.notes,
    this.paymentStatus = 'unpaid',
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final car = json['car'];
    final user = json['user'];

    return BookingModel(
      id: json['_id'] as String? ?? json['id'] as String?,
      bookingCode: json['bookingCode'] as String?,
      userId: _idFrom(user),
      userName: _nameFrom(user),
      carId: _idFrom(car),
      carName: _carNameFrom(car),
      startDate: _dateFrom(json['startDate']),
      endDate: _dateFrom(json['endDate']),
      duration: (json['duration'] as num?)?.toInt() ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? 'pending',
      pickupLocation: json['pickupLocation'] as String? ?? '',
      returnLocation: json['returnLocation'] as String? ?? '',
      notes: json['notes'] as String?,
      paymentStatus: json['paymentStatus'] as String? ?? 'unpaid',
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

  static String _carNameFrom(dynamic value) {
    if (value is Map<String, dynamic>) {
      return CarModel.fromJson(value).name;
    }
    if (value is String && value.isNotEmpty) return value;
    return '-';
  }

  static DateTime? _dateFrom(dynamic value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
