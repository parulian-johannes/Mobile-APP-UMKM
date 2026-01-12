import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import '../models/order.dart';
import '../utils/api_config.dart';

class OrderProvider with ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int? _lastOrderId;
  int? get lastOrderId => _lastOrderId;

  Future<bool> createOrder({
    required int userId,
    required List<Map<String, dynamic>> items,
    required String shippingAddress,
    double shippingCost = 0,
    String? shippingMethod,
    String? notes,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.createOrder),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': int.parse(userId.toString()),
          'items': items,
          'shipping_address': shippingAddress,
          'shipping_cost': double.parse(shippingCost.toString()),
          'shipping_method': shippingMethod,
          'notes': notes,
        }),
      );

      final data = json.decode(response.body);

      if (data['success'] == true) {
        _lastOrderId = int.parse(data['data']['order_id'].toString());
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Gagal membuat order';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchUserOrders(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.getUserOrders}?user_id=$userId'),
      );
      final data = json.decode(response.body);

      if (data['success'] == true) {
        _orders = (data['data'] as List)
            .map((item) => Order.fromJson(item))
            .toList();
        _errorMessage = null;
      } else {
        _errorMessage = data['message'] ?? 'Gagal memuat order';
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> getOrderDetail(int orderId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.getUserOrders}?order_id=$orderId'),
      );
      final data = json.decode(response.body);

      if (data['success'] == true && data['data'] != null) {
        return data['data'];
      }
      return null;
    } catch (e) {
      print('Error fetching order detail: $e');
      return null;
    }
  }
}
