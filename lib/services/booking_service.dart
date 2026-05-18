import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:paa_modul6/config/api_config.dart';
import 'package:paa_modul6/models/booking_model.dart';
import 'package:paa_modul6/services/auth_service.dart';

class BookingService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<List<BookingModel>> getBookings({String? status}) async {
    final params = <String, String>{'page': '1', 'limit': '50'};
    if (status != null && status.isNotEmpty) params['status'] = status;

    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}',
    ).replace(queryParameters: params);
    final response = await http.get(url, headers: await _authHeaders());
    final body = _decodeBody(response);

    if (response.statusCode == 200) {
      final data = body['data'] as Map<String, dynamic>? ?? {};
      final list = data['bookings'] as List<dynamic>? ?? [];
      return list
          .map((item) => BookingModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw Exception(body['message'] ?? 'Gagal mengambil data pemesanan');
  }

  static Future<BookingModel> createBooking({
    required String carId,
    required DateTime startDate,
    required DateTime endDate,
    required String pickupLocation,
    required String returnLocation,
    String? notes,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}');
    final response = await http.post(
      url,
      headers: await _authHeaders(),
      body: json.encode({
        'car': carId,
        'startDate': _formatDate(startDate),
        'endDate': _formatDate(endDate),
        'pickupLocation': pickupLocation,
        'returnLocation': returnLocation,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      }),
    );
    final body = _decodeBody(response);

    if (response.statusCode == 201) {
      return BookingModel.fromJson(
        body['data']['booking'] as Map<String, dynamic>,
      );
    }

    throw Exception(body['message'] ?? 'Gagal membuat pemesanan');
  }

  static Future<void> confirmBooking(String id) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id/confirm',
    );
    final response = await http.put(url, headers: await _authHeaders());
    if (response.statusCode != 200) {
      final body = _decodeBody(response);
      throw Exception(body['message'] ?? 'Gagal mengonfirmasi booking');
    }
  }

  static Future<void> cancelBooking(String id, {String? reason}) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.bookingsPrefix}/$id/cancel',
    );
    final payload = <String, dynamic>{};
    if (reason != null) payload['reason'] = reason;

    final response = await http.put(
      url,
      headers: await _authHeaders(),
      body: json.encode(payload),
    );
    if (response.statusCode != 200) {
      final body = _decodeBody(response);
      throw Exception(body['message'] ?? 'Gagal membatalkan booking');
    }
  }

  static String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static Map<String, dynamic> _decodeBody(http.Response response) {
    if (response.body.isEmpty) return {};
    return json.decode(response.body) as Map<String, dynamic>;
  }
}
