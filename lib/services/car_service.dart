import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:paa_modul6/config/api_config.dart';
import 'package:paa_modul6/models/car_model.dart';
import 'package:paa_modul6/services/auth_service.dart';

class CarService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> getCars({
    int page = 1,
    int limit = 10,
    String? search,
    String? type,
    String? brand,
    String? transmission,
    String? fuel,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (type != null && type.isNotEmpty) queryParams['type'] = type;
    if (brand != null && brand.isNotEmpty) queryParams['brand'] = brand;
    if (transmission != null && transmission.isNotEmpty) {
      queryParams['transmission'] = transmission;
    }
    if (fuel != null && fuel.isNotEmpty) queryParams['fuel'] = fuel;

    final url = Uri.parse(
      '${ApiConfig.baseUrl}${ApiConfig.carsPrefix}',
    ).replace(queryParameters: queryParams);
    final response = await http.get(url);
    final body = _decodeBody(response);

    if (response.statusCode == 200) {
      final data = body['data'] as Map<String, dynamic>? ?? {};
      final carsJson = data['cars'] as List<dynamic>? ?? [];
      final cars = carsJson
          .map((item) => CarModel.fromJson(item as Map<String, dynamic>))
          .toList();
      return {'cars': cars};
    }

    throw Exception(body['message'] ?? 'Gagal mengambil data mobil');
  }

  static Future<CarModel> getCarById(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$id');
    final response = await http.get(url);
    final body = _decodeBody(response);

    if (response.statusCode == 200) {
      return CarModel.fromJson(body['data']['car'] as Map<String, dynamic>);
    }

    throw Exception(body['message'] ?? 'Mobil tidak ditemukan');
  }

  static Future<CarModel> createCar(CarModel car) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}');
    final headers = await _authHeaders();
    final response = await http.post(
      url,
      headers: headers,
      body: json.encode(car.toJson()),
    );
    final body = _decodeBody(response);

    if (response.statusCode == 201) {
      return CarModel.fromJson(body['data']['car'] as Map<String, dynamic>);
    }

    throw Exception(body['message'] ?? 'Gagal menambahkan mobil');
  }

  static Future<CarModel> updateCar(String id, CarModel car) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$id');
    final headers = await _authHeaders();
    final response = await http.put(
      url,
      headers: headers,
      body: json.encode(car.toJson()),
    );
    final body = _decodeBody(response);

    if (response.statusCode == 200) {
      return CarModel.fromJson(body['data']['car'] as Map<String, dynamic>);
    }

    throw Exception(body['message'] ?? 'Gagal memperbarui data mobil');
  }

  static Future<void> deleteCar(String id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.carsPrefix}/$id');
    final headers = await _authHeaders();
    final response = await http.delete(url, headers: headers);

    if (response.statusCode != 200) {
      final body = _decodeBody(response);
      throw Exception(body['message'] ?? 'Gagal menghapus mobil');
    }
  }

  static Map<String, dynamic> _decodeBody(http.Response response) {
    if (response.body.isEmpty) return {};
    return json.decode(response.body) as Map<String, dynamic>;
  }
}
