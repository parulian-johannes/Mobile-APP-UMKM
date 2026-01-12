import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import '../models/user.dart';
import '../utils/api_config.dart';

// ===================================
// PROVIDER UNTUK AUTENTIKASI USER
// ===================================
// Mengelola login, register, logout
// Termasuk Google & Facebook login
// ===================================
class AuthProvider with ChangeNotifier {
  // State variables
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Firebase & Social Login instances
  final firebase_auth.FirebaseAuth _firebaseAuth = firebase_auth.FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
  );

  // Getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null;

  // ===================================
  // CONSTRUCTOR
  // ===================================
  AuthProvider() {
    loadUserFromPrefs();
  }

  // ===================================
  // LOAD USER DARI LOCAL STORAGE
  // ===================================
  Future<void> loadUserFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');
      if (userJson != null) {
        _user = User.fromJson(json.decode(userJson));
        notifyListeners();
      }
    } catch (e) {
      print('Error loading user: $e');
    }
  }

  // ===================================
  // LOGIN DENGAN USERNAME/PASSWORD
  // ===================================
  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.login),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'username': username,
          'password': password,
        }),
      );

      final data = json.decode(response.body);

      if (data['success'] == true) {
        _user = User.fromJson(data['data']);
        
        // Simpan ke SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', json.encode(data['data']));
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Login gagal';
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

  // ===================================
  // REGISTER AKUN BARU
  // ===================================
  Future<bool> register(String namaLengkap, String username, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.register),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'nama_lengkap': namaLengkap,
          'username': username,
          'email': email,
          'password': password,
        }),
      );

      final data = json.decode(response.body);

      if (data['success'] == true) {
        _user = User.fromJson(data['data']);
        
        // Simpan ke SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', json.encode(data['data']));
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Registrasi gagal';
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

  // ===================================
  // LOGOUT - HAPUS SESSION
  // ===================================
  Future<void> logout() async {
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    
    // Logout dari Firebase & Social providers
    try {
      await _firebaseAuth.signOut();
      await _googleSignIn.signOut();
      await FacebookAuth.instance.logOut();
    } catch (e) {
      print('Sign out error: $e');
    }
    
    notifyListeners();
  }

  // ===================================
  // LOGIN DENGAN GOOGLE
  // ===================================
  Future<bool> loginWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Trigger Google Sign In
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        _isLoading = false;
        _errorMessage = 'Login dibatalkan';
        notifyListeners();
        return false;
      }

      print('Google User: ${googleUser.email}');
      print('Google ID: ${googleUser.id}');
      print('Google Name: ${googleUser.displayName}');

      // Kirim data ke backend API
      final response = await http.post(
        Uri.parse(ApiConfig.socialLogin),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'login_type': 'google',
          'social_id': googleUser.id,
          'email': googleUser.email,
          'nama_lengkap': googleUser.displayName ?? googleUser.email,
          'profile_image': googleUser.photoUrl,
        }),
      );

      print('Response: ${response.body}');

      final data = json.decode(response.body);

      if (data['success'] == true) {
        _user = User.fromJson(data['data']);
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', json.encode(data['data']));
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Login gagal';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('Google Sign In Error: $e');
      _errorMessage = 'Error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginWithFacebook() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Facebook Sign In native
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status != LoginStatus.success) {
        _isLoading = false;
        _errorMessage = 'Login dibatalkan atau gagal';
        notifyListeners();
        return false;
      }

      // Get user data from Facebook
      final userData = await FacebookAuth.instance.getUserData();
      
      if (userData['id'] == null) {
        _isLoading = false;
        _errorMessage = 'Data tidak lengkap';
        notifyListeners();
        return false;
      }

      // Send to backend API
      final response = await http.post(
        Uri.parse(ApiConfig.socialLogin),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'login_type': 'facebook',
          'social_id': userData['id'],
          'email': userData['email'] ?? '${userData['id']}@facebook.com',
          'nama_lengkap': userData['name'] ?? 'Facebook User',
          'profile_image': userData['picture']?['data']?['url'],
        }),
      );

      final data = json.decode(response.body);

      if (data['success'] == true) {
        _user = User.fromJson(data['data']);
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user', json.encode(data['data']));
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Login gagal';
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

  Future<bool> updateProfile({
    String? namaLengkap,
    String? phone,
    String? address,
    String? newPassword,
  }) async {
    if (_user == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final Map<String, dynamic> body = {'user_id': _user!.id};
      
      if (namaLengkap != null) body['nama_lengkap'] = namaLengkap;
      if (phone != null) body['phone'] = phone;
      if (address != null) body['address'] = address;
      if (newPassword != null) body['new_password'] = newPassword;

      final response = await http.post(
        Uri.parse(ApiConfig.updateProfile),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      final data = json.decode(response.body);

      if (data['success'] == true) {
        // Reload user data
        await loadUserFromPrefs();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Update gagal';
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

  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    if (_user == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.changePassword),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': _user!.id,
          'old_password': oldPassword,
          'new_password': newPassword,
        }),
      );

      final data = json.decode(response.body);

      if (data['success'] == true) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Gagal mengubah password';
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
}
