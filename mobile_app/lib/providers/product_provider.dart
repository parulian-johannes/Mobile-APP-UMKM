import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/product.dart';
import '../utils/api_config.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<Product> get products => _searchQuery.isEmpty ? _products : _filteredProducts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<Product> getProductsByCategory(String category) {
    final productList = _searchQuery.isEmpty ? _products : _filteredProducts;
    return productList.where((p) => p.category == category).toList();
  }

  void searchProducts(String query) {
    _searchQuery = query.toLowerCase();
    
    if (_searchQuery.isEmpty) {
      _filteredProducts = [];
    } else {
      _filteredProducts = _products.where((product) {
        final name = product.name.toLowerCase();
        final description = product.description.toLowerCase();
        final category = product.category.toLowerCase();
        
        return name.contains(_searchQuery) || 
               description.contains(_searchQuery) ||
               category.contains(_searchQuery);
      }).toList();
    }
    
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _filteredProducts = [];
    notifyListeners();
  }

  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse(ApiConfig.getAllProducts));
      final data = json.decode(response.body);

      if (data['success'] == true) {
        _products = (data['data'] as List)
            .map((item) => Product.fromJson(item))
            .toList();
        _errorMessage = null;
      } else {
        _errorMessage = data['message'] ?? 'Gagal memuat produk';
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Product?> getProductDetail(int productId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.getProductDetail}?id=$productId'),
      );
      final data = json.decode(response.body);

      if (data['success'] == true) {
        return Product.fromJson(data['data']);
      }
    } catch (e) {
      print('Error getting product detail: $e');
    }
    return null;
  }
}
