import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:paa_modul6/config/api_config.dart';
import 'package:paa_modul6/models/payment_model.dart';
import 'package:paa_modul6/services/auth_service.dart';

class PaymentService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<List<PaymentModel>> getPayments({String? status}) async {
    final params = <String, String>{'page': '1', 'limit': '50'};
    if (status != null && status.isNotEmpty) params['status'] = status;

    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}',
    ).replace(queryParameters: params);
    final response = await http.get(url, headers: await _authHeaders());
    final body = _decodeBody(response);

    if (response.statusCode == 200) {
      final data = body['data'] as Map<String, dynamic>? ?? {};
      final list = data['payments'] as List<dynamic>? ?? [];
      return list
          .map((item) => PaymentModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw Exception(body['message'] ?? 'Gagal mengambil data pembayaran');
  }

  static Future<PaymentModel> createPayment({
    required String bookingId,
    required String method,
    String? bankName,
    String? accountNumber,
    String? accountName,
    String? transactionId,
    String? notes,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}');
    final response = await http.post(
      url,
      headers: await _authHeaders(),
      body: json.encode({
        'bookingId': bookingId,
        'method': method,
        if (bankName != null && bankName.isNotEmpty) 'bankName': bankName,
        if (accountNumber != null && accountNumber.isNotEmpty)
          'accountNumber': accountNumber,
        if (accountName != null && accountName.isNotEmpty)
          'accountName': accountName,
        if (transactionId != null && transactionId.isNotEmpty)
          'transactionId': transactionId,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      }),
    );
    final body = _decodeBody(response);

    if (response.statusCode == 201) {
      return PaymentModel.fromJson(
        body['data']['payment'] as Map<String, dynamic>,
      );
    }

    throw Exception(body['message'] ?? 'Gagal membuat pembayaran');
  }

  static Future<void> verifyPayment({
    required String id,
    required String status,
    String? notes,
  }) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.paymentsPrefix}/$id/verify',
    );
    final response = await http.put(
      url,
      headers: await _authHeaders(),
      body: json.encode({
        'status': status,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      }),
    );

    if (response.statusCode != 200) {
      final body = _decodeBody(response);
      throw Exception(body['message'] ?? 'Gagal memverifikasi pembayaran');
    }
  }

  static Map<String, dynamic> _decodeBody(http.Response response) {
    if (response.body.isEmpty) return {};
    return json.decode(response.body) as Map<String, dynamic>;
  }
}
