import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/api_config.dart';
import '../utils/maps_service.dart';
import '../utils/distance_calculator.dart';
import '../widgets/city_search_dialog.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../utils/theme.dart';
import 'payment_method_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  final _cityController = TextEditingController();
  final _postcodeController = TextEditingController();
  
  double shippingCost = 0;
  bool _isCalculatingShipping = false;
  String _selectedCity = '';
  String _selectedPlaceId = '';
  double? _destLat;
  double? _destLng;

  // Pricing rule: consistent formula based on distance
  // total = max(minFee, baseFee + ceil(distanceKm) * perKmFee)
  final int _minFee = 10000; // Rp 10.000 minimum
  final int _baseFee = 5000; // Rp 5.000 base
  final int _perKmFee = 2500; // Rp 2.500 per km

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    _cityController.dispose();
    _postcodeController.dispose();
    super.dispose();
  }

  Future<void> _calculateShipping() async {
    if (_selectedCity.isEmpty) {
      Get.snackbar(
        'Pilih Kota',
        'Silakan pilih kota/kabupaten tujuan terlebih dahulu',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    // Jika koordinat belum tersedia (misal pilih dari data lokal tanpa lat/lng), beritahu pengguna
    if (_destLat == null || _destLng == null) {
      Get.snackbar(
        'Koordinat belum tersedia',
        'Pilih kota dari daftar API (online) atau aktifkan Google Maps API key agar koordinat dapat diambil. Tanpa koordinat, ongkir tidak dapat dihitung.',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    setState(() {
      _isCalculatingShipping = true;
    });

    try {
      // Hitung jarak: gunakan Haversine agar tidak tergantung Google Distance Matrix
      final distanceKm = DistanceCalculator.haversineKm(
        lat1: ApiConfig.storeLat,
        lng1: ApiConfig.storeLng,
        lat2: _destLat!,
        lng2: _destLng!,
      );

      final int computed = _computePrice(distanceKm);

      setState(() {
        shippingCost = computed.toDouble();
        _isCalculatingShipping = false;
      });
    } catch (e) {
      setState(() => _isCalculatingShipping = false);
      Get.snackbar(
        'Gagal Menghitung',
        'Terjadi kesalahan: $e',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  int _computePrice(double distanceKm) {
    final int km = distanceKm.ceil();
    final int price = _baseFee + (km * _perKmFee);
    return price < _minFee ? _minFee : price;
  }

  Future<void> _openMaps() async {
    const double latitude = -6.9774;
    const double longitude = 110.4204;
    
    // Try geo URI first (works better on Android)
    final Uri geoUri = Uri.parse('geo:$latitude,$longitude?q=$latitude,$longitude(Warung Ajib)');
    final Uri mapsUri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$latitude,$longitude');
    
    try {
      // Try geo URI first
      if (await canLaunchUrl(geoUri)) {
        await launchUrl(geoUri, mode: LaunchMode.externalApplication);
        return;
      }
      
      // Fallback to web Maps
      if (await canLaunchUrl(mapsUri)) {
        await launchUrl(mapsUri, mode: LaunchMode.externalApplication);
        return;
      }
      
      // If all fails
      Get.snackbar(
        'Error',
        'Tidak dapat membuka Maps. Pastikan Google Maps terinstall.',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal membuka Maps: $e',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> _handleCheckout() async {
    if (_formKey.currentState!.validate()) {
      if (shippingCost == 0) {
        Get.snackbar(
          'Hitung Ongkir',
          'Silakan hitung ongkir terlebih dahulu',
          backgroundColor: AppTheme.errorColor,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
        return;
      }

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final cartProvider = Provider.of<CartProvider>(context, listen: false);
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);

      // Validate stock for all items
      for (var item in cartProvider.items) {
        if (item.product.stock <= 0) {
          Get.snackbar(
            'Stok Habis',
            '${item.product.name} sudah habis stoknya. Silakan hapus dari keranjang.',
            backgroundColor: AppTheme.errorColor,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP,
          );
          return;
        }
        if (item.quantity > item.product.stock) {
          Get.snackbar(
            'Stok Tidak Cukup',
            '${item.product.name} hanya tersedia ${item.product.stock} item',
            backgroundColor: AppTheme.errorColor,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP,
          );
          return;
        }
      }

      final items = cartProvider.items.map((item) => item.toJson()).toList();
      
      final fullAddress = '${_addressController.text}\nKota: $_selectedCity\nKode Pos: ${_postcodeController.text}';

      final success = await orderProvider.createOrder(
        userId: authProvider.user!.id,
        items: items,
        shippingAddress: fullAddress,
        shippingCost: shippingCost,
        shippingMethod: 'Regular',
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      if (success) {
        final orderId = orderProvider.lastOrderId;
        final grandTotal = cartProvider.totalPrice + shippingCost;
        
        cartProvider.clearCart();
        
        // Go to payment method selection
        Get.off(
          () => PaymentMethodScreen(
            orderId: orderId!,
            totalAmount: grandTotal,
          ),
          transition: Transition.rightToLeft,
        );
      } else {
        Get.snackbar(
          'Gagal',
          orderProvider.errorMessage ?? 'Gagal membuat order',
          backgroundColor: AppTheme.errorColor,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order Summary
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ringkasan Pesanan',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            ...cartProvider.items.map((item) {
                              return Padding(
                                padding: EdgeInsets.only(bottom: 8.h),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${item.product.name} x${item.quantity}',
                                        style: TextStyle(fontSize: 14.sp),
                                      ),
                                    ),
                                    Text(
                                      currencyFormat.format(item.product.price * item.quantity),
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            Divider(height: 24.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Subtotal', style: TextStyle(fontSize: 14.sp)),
                                Text(
                                  currencyFormat.format(cartProvider.totalPrice),
                                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Ongkir', style: TextStyle(fontSize: 14.sp)),
                                Text(
                                  shippingCost > 0 ? currencyFormat.format(shippingCost) : '-',
                                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            Divider(height: 24.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                Text(
                                  currencyFormat.format(cartProvider.totalPrice + shippingCost),
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 24.h),
                    
                    // Shipping Address
                    Text(
                      'Alamat Pengiriman',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    
                    TextFormField(
                      controller: _addressController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Jalan, nomor rumah, RT/RW, kelurahan',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.location_on),
                          onPressed: _openMaps,
                          tooltip: 'Buka Maps',
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Alamat tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    
                    SizedBox(height: 12.h),
                    
                    // City Selector (Search via Google Places)
                    TextFormField(
                      controller: _cityController,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: 'Kota/Kabupaten Tujuan',
                        hintText: 'Cari kota/kabupaten',
                        suffixIcon: Icon(Icons.search),
                      ),
                      onTap: () async {
                        final result = await showModalBottomSheet<Map<String, String>>(
                          context: context,
                          isScrollControlled: true,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
                          ),
                          builder: (_) => const CitySearchDialog(),
                        );
                        if (result != null) {
                          // Dismiss keyboard if still shown
                          FocusScope.of(context).unfocus();

                          if (result['source'] == 'local') {
                            final name = result['name'] ?? '';
                            setState(() {
                              _selectedCity = name;
                              _selectedPlaceId = '';
                              _cityController.text = name;
                              shippingCost = 0;
                              // Koordinat belum diketahui tanpa Google API
                              _destLat = null;
                              _destLng = null;
                            });
                          } else if (result['source'] == 'api') {
                            final name = result['name'] ?? '';
                            final lat = double.tryParse(result['lat'] ?? '');
                            final lng = double.tryParse(result['lng'] ?? '');
                            setState(() {
                              _selectedCity = name;
                              _selectedPlaceId = '';
                              _cityController.text = name;
                              shippingCost = 0;
                              _destLat = lat;
                              _destLng = lng;
                            });
                          } else {
                            final desc = result['description'] ?? '';
                            final placeId = result['place_id'] ?? '';
                            setState(() {
                              _selectedCity = desc;
                              _selectedPlaceId = placeId;
                              _cityController.text = desc;
                              shippingCost = 0; // reset until calculated
                            });
                            // Resolve lat/lng via Places
                            final loc = await MapsService.getPlaceLatLng(placeId);
                            if (loc != null) {
                              setState(() {
                                _destLat = loc['lat'];
                                _destLng = loc['lng'];
                              });
                            }
                          }
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Pilih kota/kabupaten tujuan';
                        }
                        return null;
                      },
                    ),
                    
                    SizedBox(height: 12.h),
                    
                    // Postcode
                    TextFormField(
                      controller: _postcodeController,
                      keyboardType: TextInputType.number,
                      maxLength: 5,
                      decoration: const InputDecoration(
                        labelText: 'Kode Pos',
                        hintText: 'Contoh: 50123',
                        counterText: '',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Kode pos tidak boleh kosong';
                        }
                        if (value.length != 5) {
                          return 'Kode pos harus 5 digit';
                        }
                        return null;
                      },
                    ),
                    
                    SizedBox(height: 16.h),
                    
                    // Calculate Shipping Button
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isCalculatingShipping ? null : _calculateShipping,
                        icon: _isCalculatingShipping
                            ? SizedBox(
                                width: 16.w,
                                height: 16.h,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(AppTheme.primaryColor),
                                ),
                              )
                            : const Icon(Icons.calculate),
                        label: Text(_isCalculatingShipping ? 'Menghitung...' : 'Hitung Ongkir'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primaryColor,
                          side: BorderSide(color: AppTheme.primaryColor),
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 24.h),
                    
                    // Notes (Optional)
                    Text(
                      'Catatan (Opsional)',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Tambahkan catatan untuk penjual',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Bottom Button
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: orderProvider.isLoading ? null : _handleCheckout,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: orderProvider.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.payment),
                          SizedBox(width: 8.w),
                          Text(
                            'Lanjut ke Pembayaran',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
