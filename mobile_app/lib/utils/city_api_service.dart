import 'dart:convert';
import 'package:dio/dio.dart';
import './api_config.dart';

class CityApiService {
  static final Dio _dio = Dio(BaseOptions(connectTimeout: const Duration(seconds: 10), receiveTimeout: const Duration(seconds: 10)));

  static Future<List<Map<String, dynamic>>> search(String query, {int limit = 50}) async {
    final uri = Uri.parse(ApiConfig.searchCities).replace(queryParameters: {
      'q': query,
      'limit': limit.toString(),
    });
    final resp = await _dio.getUri(uri);
    if (resp.statusCode != 200) return [];
    final data = resp.data is String ? json.decode(resp.data) : resp.data;
    if (data is Map && data['success'] == true) {
      final List list = data['data'] ?? [];
      return list.cast<Map<String, dynamic>>();
    }
    return [];
  }
}
