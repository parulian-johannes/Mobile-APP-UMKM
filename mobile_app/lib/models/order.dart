class Order {
  final int id;
  final String orderNumber;
  final double totalPrice;
  final double shippingCost;
  final double grandTotal;
  final String shippingAddress;
  final String? shippingMethod;
  final String? paymentProof;
  final String status;
  final String? notes;
  final String createdAt;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.orderNumber,
    required this.totalPrice,
    required this.shippingCost,
    required this.grandTotal,
    required this.shippingAddress,
    this.shippingMethod,
    this.paymentProof,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: int.parse(json['id'].toString()),
      orderNumber: json['order_number'] ?? '',
      totalPrice: double.parse(json['total_price'].toString()),
      shippingCost: double.parse(json['shipping_cost'].toString()),
      grandTotal: double.parse(json['grand_total'].toString()),
      shippingAddress: json['shipping_address'] ?? '',
      shippingMethod: json['shipping_method'],
      paymentProof: json['payment_proof'],
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      createdAt: json['created_at'] ?? '',
      items: (json['items'] as List?)
              ?.map((item) => OrderItem.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class OrderItem {
  final int productId;
  final String productName;
  final double productPrice;
  final int quantity;
  final double subtotal;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.productPrice,
    required this.quantity,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: int.parse(json['product_id'].toString()),
      productName: json['product_name'] ?? '',
      productPrice: double.parse(json['product_price'].toString()),
      quantity: int.parse(json['quantity'].toString()),
      subtotal: double.parse(json['subtotal'].toString()),
    );
  }
}
