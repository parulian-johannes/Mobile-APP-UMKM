import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../providers/order_provider.dart';
import '../utils/theme.dart';

class OrderTrackingScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const OrderTrackingScreen({Key? key, required this.order}) : super(key: key);

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  late Map<String, dynamic> _currentOrder;
  bool _isRefreshing = false;
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _currentOrder = widget.order;
    
    // Auto-refresh setiap 10 detik
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (mounted) {
        _refreshOrderData(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  Map<String, dynamic> get order => _currentOrder;

  Future<void> _refreshOrderData({bool silent = false}) async {
    if (!silent) {
      setState(() => _isRefreshing = true);
    }
    
    print('ðŸ”„ Refreshing order data... (silent: $silent)');
    
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final orderId = int.parse(_currentOrder['id'].toString());
    
    print('ðŸ“Œ Current order ID: $orderId');
    print('ðŸ“Œ Current status: ${_currentOrder['status']}');
    
    final updatedOrder = await orderProvider.getOrderDetail(orderId);
    
    if (updatedOrder != null) {
      print('âœ… Updated order received');
      print('ðŸ“Š New status: ${updatedOrder['status']}');
      
      setState(() {
        _currentOrder = updatedOrder;
        if (!silent) _isRefreshing = false;
      });
      
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Data pesanan berhasil diperbarui'),
            backgroundColor: AppTheme.successColor,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } else {
      print('âŒ Failed to get updated order');
      
      if (!silent) {
        setState(() => _isRefreshing = false);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Gagal memperbarui data'),
              backgroundColor: AppTheme.errorColor,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  // Status mapping
  final Map<String, Map<String, dynamic>> statusInfo = {
    'pending': {
      'label': 'Pending',
      'icon': Icons.schedule,
      'color': Colors.orange,
      'description': 'Pesanan sedang diproses',
    },
    'processing': {
      'label': 'Diproses',
      'icon': Icons.shopping_bag,
      'color': Colors.blue,
      'description': 'Pesanan sedang disiapkan',
    },
    'shipped': {
      'label': 'Dikirim',
      'icon': Icons.local_shipping,
      'color': Colors.purple,
      'description': 'Pesanan dalam perjalanan',
    },
    'delivered': {
      'label': 'Selesai',
      'icon': Icons.check_circle,
      'color': Colors.green,
      'description': 'Pesanan telah diterima',
    },
    'cancelled': {
      'label': 'Dibatalkan',
      'icon': Icons.cancel,
      'color': Colors.red,
      'description': 'Pesanan telah dibatalkan',
    },
  };

  // Status order (timeline)
  final List<String> statusOrder = [
    'pending',
    'processing',
    'shipped',
    'delivered',
  ];

  int getCurrentStatusIndex() {
    String currentStatus = _currentOrder['status'] ?? 'pending';
    print('🔍 getCurrentStatusIndex: status = $currentStatus');
    if (currentStatus == 'cancelled') return -1;
    int index = statusOrder.indexOf(currentStatus);
    print('🔍 Found index: $index');
    return index;
  }

  @override
  Widget build(BuildContext context) {
    String currentStatus = _currentOrder['status'] ?? 'pending';
    int currentIndex = getCurrentStatusIndex();
    bool isCancelled = (currentStatus == 'cancelled');
    
    print('ðŸŽ¨ Building UI - Current Status: $currentStatus, Index: $currentIndex');

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Lacak Pesanan', style: TextStyle(fontSize: 18.sp)),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _refreshOrderData,
        child: _isRefreshing
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppTheme.primaryColor),
                    SizedBox(height: 16.h),
                    Text('Memperbarui data pesanan...'),
                  ],
                ),
              )
            : SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Info Card
              _buildOrderInfoCard(),
              SizedBox(height: 20.h),

              // Timeline or Cancelled Status
              if (isCancelled)
                _buildCancelledCard()
              else
                _buildStatusTimeline(currentIndex),

              SizedBox(height: 20.h),

              // Order Items
              _buildOrderItems(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderInfoCard() {
    print('ðŸ“¦ Building order info card - Order Number: ${_currentOrder['order_number']}');
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'No. Pesanan',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                '#${_currentOrder['order_number'] ?? '-'}',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tanggal Pesanan',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                _formatDate(_currentOrder['created_at']),
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Pembayaran',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                'Rp ${_formatCurrency(_currentOrder['grand_total'])}',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCancelledCard() {
    var info = statusInfo['cancelled']!;
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        children: [
          Icon(
            info['icon'] as IconData,
            size: 80.sp,
            color: info['color'] as Color,
          ),
          SizedBox(height: 16.h),
          Text(
            info['label'] as String,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: info['color'] as Color,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            info['description'] as String,
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: Colors.red[300]!),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.info_outline, color: Colors.red[700], size: 18.sp),
                SizedBox(width: 8.w),
                Text(
                  'Pesanan ini telah dibatalkan oleh admin',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.red[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTimeline(int currentIndex) {
    print('â±ï¸ Building timeline - Current Index: $currentIndex, Status: ${_currentOrder['status']}');
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Status Pesanan',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 20.h),
          ...List.generate(statusOrder.length, (index) {
            String statusKey = statusOrder[index];
            var info = statusInfo[statusKey]!;
            bool isActive = index <= currentIndex;
            bool isCurrent = index == currentIndex;
            bool isLast = index == statusOrder.length - 1;
            
            print('🎯 Timeline Item $index: $statusKey - isActive: $isActive (currentIndex: $currentIndex)');

            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon Circle
                    Column(
                      children: [
                        Container(
                          width: 40.w,
                          height: 40.w,
                          decoration: BoxDecoration(
                            color: isActive
                                ? info['color'] as Color
                                : Colors.grey[300],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            info['icon'] as IconData,
                            color: Colors.white,
                            size: 20.sp,
                          ),
                        ),
                        if (!isLast)
                          Container(
                            width: 2.w,
                            height: 40.h,
                            color: isActive ? Colors.grey[400] : Colors.grey[300],
                          ),
                      ],
                    ),
                    SizedBox(width: 16.w),
                    // Status Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            info['label'] as String,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                              color: isActive ? Colors.black87 : Colors.grey[400],
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            info['description'] as String,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: isActive ? Colors.grey[600] : Colors.grey[400],
                            ),
                          ),
                          if (isCurrent)
                            Padding(
                              padding: EdgeInsets.only(top: 8.h),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: (info['color'] as Color).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                                child: Text(
                                  'Status Saat Ini',
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    color: info['color'] as Color,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (!isLast) SizedBox(height: 8.h),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildOrderItems() {
    List<dynamic> items = _currentOrder['items'] ?? [];

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detail Pesanan',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12.h),
          ...items.map((item) {
            return Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['product_name'] ?? '-',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '${item['quantity']}x @ Rp ${_formatCurrency(item['product_price'])}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Rp ${_formatCurrency(item['subtotal'])}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          Divider(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subtotal',
                style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
              ),
              Text(
                'Rp ${_formatCurrency(_currentOrder['total_price'])}',
                style: TextStyle(fontSize: 12.sp),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ongkir',
                style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
              ),
              Text(
                'Rp ${_formatCurrency(_currentOrder['shipping_cost'])}',
                style: TextStyle(fontSize: 12.sp),
              ),
            ],
          ),
          Divider(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Rp ${_formatCurrency(_currentOrder['grand_total'])}',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    try {
      DateTime dt = DateTime.parse(date.toString());
      return DateFormat('dd MMM yyyy, HH:mm').format(dt);
    } catch (e) {
      return date.toString();
    }
  }

  String _formatCurrency(dynamic amount) {
    if (amount == null) return '0';
    try {
      double value = double.parse(amount.toString());
      return NumberFormat('#,###', 'id_ID').format(value);
    } catch (e) {
      return amount.toString();
    }
  }
}
