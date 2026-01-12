import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:http_parser/http_parser.dart';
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
      final url = '${ApiConfig.getUserOrders}?order_id=$orderId';
      print('🔄 Fetching order detail from: $url');
      
      final response = await http.get(
        Uri.parse(url),
      );
      
      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');
      
      final data = json.decode(response.body);

      if (data['success'] == true && data['data'] != null) {
        print('✅ Order detail fetched successfully');
        print('📊 Order status: ${data['data']['status']}');
        return data['data'];
      }
      print('❌ No data in response');
      return null;
    } catch (e) {
      print('❌ Error fetching order detail: $e');
      return null;
    }
  }

  // Set payment method (for COD)
  Future<bool> setPaymentMethod({
    required int orderId,
    required String paymentMethod,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.setPaymentMethod),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'order_id': orderId,
          'payment_method': paymentMethod,
        }),
      );

      final data = json.decode(response.body);

      if (data['success'] == true) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Gagal set payment method';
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

  // Upload payment proof (for Transfer and QRIS)
  Future<bool> uploadPaymentProof({
    required int orderId,
    required File imageFile,
    String paymentMethod = 'transfer', // Default to transfer for backward compatibility
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConfig.uploadPayment),
      );

      request.fields['order_id'] = orderId.toString();
      request.fields['payment_method'] = paymentMethod;

      var stream = http.ByteStream(imageFile.openRead());
      var length = await imageFile.length();

      var multipartFile = http.MultipartFile(
        'payment_proof',
        stream,
        length,
        filename: 'payment_${orderId}_${DateTime.now().millisecondsSinceEpoch}.jpg',
        contentType: MediaType('image', 'jpeg'),
      );

      request.files.add(multipartFile);

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      var data = json.decode(response.body);

      if (data['success'] == true) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Gagal upload bukti pembayaran';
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

  // Remove order from local list only (not from database)
  void removeOrderFromLocal(int orderId) {
    _orders.removeWhere((order) => order.id == orderId);
    notifyListeners();
  }
}
