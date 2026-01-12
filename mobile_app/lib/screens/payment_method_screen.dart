import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/order_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import 'home_screen.dart';

class PaymentMethodScreen extends StatefulWidget {
  final int orderId;
  final double totalAmount;

  const PaymentMethodScreen({
    super.key,
    required this.orderId,
    required this.totalAmount,
  });

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  String _selectedMethod = 'transfer'; // transfer, qris, or cod
  File? _proofImage;
  final _picker = ImagePicker();
  bool _isUploading = false;
  final ScreenshotController _screenshotController = ScreenshotController();

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile != null) {
      setState(() {
        _proofImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _submitPayment() async {
    if ((_selectedMethod == 'transfer' || _selectedMethod == 'qris') && _proofImage == null) {
      Get.snackbar(
        _selectedMethod == 'transfer' ? 'Upload Bukti Transfer' : 'Upload Bukti Pembayaran QRIS',
        _selectedMethod == 'transfer' 
            ? 'Silakan upload bukti transfer terlebih dahulu'
            : 'Silakan upload bukti pembayaran QRIS terlebih dahulu',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    setState(() => _isUploading = true);

    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    bool success;
    if (_selectedMethod == 'transfer' || _selectedMethod == 'qris') {
      // Upload transfer/qris proof
      success = await orderProvider.uploadPaymentProof(
        orderId: widget.orderId,
        imageFile: _proofImage!,
        paymentMethod: _selectedMethod,
      );
    } else {
      // COD - just set payment method
      success = await orderProvider.setPaymentMethod(
        orderId: widget.orderId,
        paymentMethod: 'cod',
      );
    }

    setState(() => _isUploading = false);

    if (success) {
      Get.offAll(
        () => const HomeScreen(),
        transition: Transition.fadeIn,
      );
      
      Get.snackbar(
        'Pesanan Berhasil! ✓',
        _selectedMethod == 'cod'
            ? 'Pesanan berhasil dibuat dengan pembayaran COD.'
            : _selectedMethod == 'qris'
                ? 'Bukti pembayaran QRIS berhasil dikirim. Admin akan memverifikasi pembayaran Anda.'
                : 'Bukti transfer berhasil dikirim. Admin akan memverifikasi pembayaran Anda.',
        backgroundColor: AppTheme.successColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 4),
        icon: const Icon(Icons.check_circle, color: Colors.white, size: 28),
      );
    } else {
      Get.snackbar(
        'Gagal',
        orderProvider.errorMessage ?? 'Gagal memproses pembayaran',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  Future<void> _downloadReceipt() async {
    try {
      Get.snackbar(
        'Membuat Nota...',
        'Mohon tunggu',
        backgroundColor: AppTheme.primaryColor.withOpacity(0.8),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );

      // Capture screenshot
      final image = await _screenshotController.capture();
      
      if (image == null) {
        throw Exception('Gagal capture nota');
      }

      // Get downloads directory - Android 10+ sudah otomatis punya akses ke Downloads
      Directory? directory;
      if (Platform.isAndroid) {
        // Untuk Android, langsung ke Downloads tanpa permission
        directory = Directory('/storage/emulated/0/Download');
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      // Create file with unique name
      final fileName = 'Nota_ORD${widget.orderId.toString().padLeft(6, '0')}_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${directory.path}/$fileName');
      
      // Save image
      await file.writeAsBytes(image);

      Get.snackbar(
        'Berhasil! ✓',
        'Nota disimpan di: Downloads/$fileName',
        backgroundColor: AppTheme.successColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 4),
        icon: const Icon(Icons.download_done, color: Colors.white, size: 28),
      );
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Gagal menyimpan nota: $e',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  void _showReceipt() {
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    final now = DateTime.now();
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Screenshot(
          controller: _screenshotController,
          child: Container(
            width: double.maxFinite,
            padding: EdgeInsets.all(24.w),
            color: Colors.white,
            child: SingleChildScrollView(
              child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Text(
                  'NOTA PEMBAYARAN',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Warung Ajib',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Bandungrejo, Mranggen, Demak',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppTheme.textSecondary,
                  ),
                ),
                Divider(height: 24.h, thickness: 2),
                
                // Order Info
                _buildReceiptRow('No. Pesanan', 'ORD${widget.orderId.toString().padLeft(6, '0')}', isBold: true),
                _buildReceiptRow('Tanggal', dateFormat.format(now)),
                _buildReceiptRow('Pembeli', user?.namaLengkap ?? '-'),
                SizedBox(height: 16.h),
                
                // Payment Details
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Detail Pembayaran',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                _buildReceiptRow('Metode', _selectedMethod == 'cod' ? 'Cash on Delivery (COD)' : _selectedMethod == 'qris' ? 'QRIS' : 'Transfer Bank'),
                _buildReceiptRow('Total Pembayaran', currencyFormat.format(widget.totalAmount), isBold: true, isLarge: true),
                
                Divider(height: 24.h, thickness: 2),
                
                // Footer
                Text(
                  'Terima kasih telah berbelanja!',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppTheme.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                Text(
                  'Silakan lacak pesanan Anda di menu Riwayat',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppTheme.textSecondary,
                  ),
                ),
                SizedBox(height: 16.h),
                
                // Download & Close Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Get.back(); // Close dialog first
                          _downloadReceipt(); // Then download
                        },
                        icon: const Icon(Icons.download),
                        label: const Text('Download'),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          side: BorderSide(color: AppTheme.primaryColor),
                          foregroundColor: AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Get.back();
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: const Text('Tutup'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {bool isBold = false, bool isLarge = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isLarge ? 14.sp : 12.sp,
              color: AppTheme.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isLarge ? 16.sp : 12.sp,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Metode Pembayaran'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Total Amount Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Pembayaran:',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            currencyFormat.format(widget.totalAmount),
                            style: TextStyle(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 24.h),
                  
                  Text(
                    'Pilih Metode Pembayaran',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  
                  SizedBox(height: 16.h),
                  
                  // Payment Methods
                  _buildPaymentMethodCard('transfer', 'Transfer Bank', Icons.account_balance),
                  SizedBox(height: 12.h),
                  _buildPaymentMethodCard('qris', 'QRIS', Icons.qr_code_2),
                  SizedBox(height: 12.h),
                  _buildPaymentMethodCard('cod', 'Cash on Delivery (COD)', Icons.money),
                  
                  SizedBox(height: 24.h),
                  
                  // Transfer Instructions
                  if (_selectedMethod == 'transfer') ...[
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
                            Row(
                              children: [
                                Icon(Icons.info_outline, color: AppTheme.primaryColor, size: 20.sp),
                                SizedBox(width: 8.w),
                                Text(
                                  'Informasi Transfer',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            
                            // BCA
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bank BCA',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade900,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'No. Rek: 1234567890',
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                  Text(
                                    'A.n. Warung Ajib',
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                ],
                              ),
                            ),
                            
                            SizedBox(height: 12.h),
                            
                            // Mandiri
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bank Mandiri',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange.shade900,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'No. Rek: 0987654321',
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                  Text(
                                    'A.n. Warung Ajib',
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 24.h),
                    
                    // Upload Proof
                    Text(
                      'Upload Bukti Transfer',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: _proofImage != null ? 250.h : 120.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: _proofImage != null
                              ? Colors.transparent
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: _proofImage != null ? AppTheme.primaryColor : Colors.grey.shade300,
                            width: 2,
                          ),
                        ),
                        child: _proofImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12.r),
                                child: Image.file(
                                  _proofImage!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.cloud_upload,
                                    size: 48.sp,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'Tap untuk upload bukti transfer',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    
                    if (_proofImage != null) ...[
                      SizedBox(height: 12.h),
                      ElevatedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.edit),
                        label: const Text('Ganti Gambar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),
                      ),
                    ],
                  ],
                  
                  // QRIS Instructions
                  if (_selectedMethod == 'qris') ...[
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
                            Row(
                              children: [
                                Icon(Icons.qr_code_2, color: AppTheme.primaryColor, size: 24.sp),
                                SizedBox(width: 8.w),
                                Text(
                                  'Scan QR Code',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            Container(
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8.r),
                                    child: Image.asset(
                                      'assets/images/qris_warung_ajib.jpg',
                                      width: 250.w,
                                      height: 250.w,
                                      fit: BoxFit.contain,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          width: 200.w,
                                          height: 200.w,
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade100,
                                            borderRadius: BorderRadius.circular(8.r),
                                          ),
                                          child: Icon(
                                            Icons.qr_code_2,
                                            size: 150.sp,
                                            color: Colors.grey.shade400,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  Text(
                                    'Scan QR Code dengan aplikasi mobile banking Anda',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20.sp),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Text(
                                      'Pastikan nominal yang dibayarkan sesuai dengan total tagihan',
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        color: Colors.blue.shade700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    SizedBox(height: 24.h),
                    
                    // Upload Proof
                    Text(
                      'Upload Bukti Pembayaran QRIS',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: _proofImage != null ? 250.h : 120.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: _proofImage != null
                              ? Colors.transparent
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: _proofImage != null ? AppTheme.primaryColor : Colors.grey.shade300,
                            width: 2,
                          ),
                        ),
                        child: _proofImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12.r),
                                child: Image.file(
                                  _proofImage!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.cloud_upload,
                                    size: 48.sp,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'Tap untuk upload bukti pembayaran',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    
                    if (_proofImage != null) ...[
                      SizedBox(height: 12.h),
                      ElevatedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.edit),
                        label: const Text('Ganti Gambar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),
                      ),
                    ],
                  ],
                  
                  // COD Instructions
                  if (_selectedMethod == 'cod') ...[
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
                            Row(
                              children: [
                                Icon(Icons.info_outline, color: AppTheme.primaryColor, size: 20.sp),
                                SizedBox(width: 8.w),
                                Text(
                                  'Informasi COD',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              'Pembayaran akan dilakukan saat barang diterima.',
                              style: TextStyle(fontSize: 14.sp),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Siapkan uang tunai sesuai total pembayaran:',
                              style: TextStyle(fontSize: 14.sp),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              currencyFormat.format(widget.totalAmount),
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Konfirmasi Pembayaran Button
                ElevatedButton(
                  onPressed: _isUploading ? null : _submitPayment,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    minimumSize: Size(double.infinity, 48.h),
                  ),
                  child: _isUploading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'Konfirmasi Pembayaran',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
                
                // Cetak Nota Button
                SizedBox(height: 12.h),
                OutlinedButton.icon(
                  onPressed: _showReceipt,
                  icon: const Icon(Icons.receipt_long),
                  label: const Text('Cetak Nota'),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    side: BorderSide(color: AppTheme.primaryColor),
                    foregroundColor: AppTheme.primaryColor,
                    minimumSize: Size(double.infinity, 48.h),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard(String method, String title, IconData icon) {
    final isSelected = _selectedMethod == method;
    
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = method),
      child: Card(
        elevation: isSelected ? 4 : 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
          side: BorderSide(
            color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              Icon(
                icon,
                size: 32.sp,
                color: isSelected ? AppTheme.primaryColor : Colors.grey,
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: AppTheme.primaryColor,
                  size: 24.sp,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
