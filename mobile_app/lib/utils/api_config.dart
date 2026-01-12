class ApiConfig {
  // Change this to your server IP address
  // For Physical Device: Use computer IP address (192.168.1.7)
  // For Android Emulator: Use 10.0.2.2
  static const String baseUrl = 'http://192.168.1.7/warung_ajib/backend_api';
  
  // Auth endpoints
  static const String login = '$baseUrl/api/auth/login.php';
  static const String register = '$baseUrl/api/auth/register.php';
  static const String socialLogin = '$baseUrl/api/auth/social_login.php';
  static const String changePassword = '$baseUrl/api/auth/change_password.php';
  
  // Product endpoints
  static const String getAllProducts = '$baseUrl/api/products/get_all.php';
  static const String getProductDetail = '$baseUrl/api/products/get_detail.php';
  
  // Order endpoints
  static const String createOrder = '$baseUrl/api/orders/create.php';
  static const String getUserOrders = '$baseUrl/api/orders/get_user_orders.php';
  static const String uploadPayment = '$baseUrl/api/orders/upload_payment.php';
  static const String setPaymentMethod = '$baseUrl/api/orders/set_payment_method.php';
  
  // Settings endpoints
  static const String getSettings = '$baseUrl/api/settings/get_all.php';
  
  // User endpoints
  static const String updateProfile = '$baseUrl/api/users/update_profile.php';
  
  // Image base URL
  static const String imageBaseUrl = '$baseUrl/uploads';

  // Google Maps API (used for city search and distance calculation)
  // Replace with your actual API key from Google Cloud Console.
  static const String googleMapsApiKey = 'REPLACE_WITH_YOUR_GOOGLE_MAPS_API_KEY';

  // Store coordinates (Warung Ajib)
  static const double storeLat = -6.9774;
  static const double storeLng = 110.4204;

  // Location endpoints (custom backend for Indonesian cities with coords)
  static const String searchCities = '$baseUrl/api/locations/search_cities.php';
}
