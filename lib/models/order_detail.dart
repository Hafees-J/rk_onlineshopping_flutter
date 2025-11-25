// models/order_detail.dart
import 'order_item.dart';

class OrderDetail {
  final int id;
  final String customerName;
  final String customerEmail;
  final String customerMobile;
  final String shopName;
  final String status;
  final String paymentStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<OrderItem> items;
  final double taxableTotal;
  final double gst;
  final double deliveryCharge;
  final double totalPrice;
  final Map<String, dynamic>? deliveryAddressDetails;

  OrderDetail({
    required this.id,
    required this.customerName,
    required this.customerEmail,
    required this.customerMobile,
    required this.shopName,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
    required this.updatedAt,
    required this.items,
    required this.taxableTotal,
    required this.gst,
    required this.deliveryCharge,
    required this.totalPrice,
    required this.deliveryAddressDetails,
  });

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    double _parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      if (v is String) return double.tryParse(v) ?? 0.0;
      return 0.0;
    }

    DateTime? _parseDate(String? s) {
      if (s == null) return null;
      try {
        return DateTime.parse(s).toLocal();
      } catch (_) {
        return null;
      }
    }

    final itemsJson = (json['items'] as List<dynamic>?) ?? [];
    final items = itemsJson.map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e))).toList();

    return OrderDetail(
      id: json['id'],
      customerName: json['customer_name'] ?? '',
      customerEmail: json['customer_email'] ?? '',
      customerMobile: json['customer_mobile'] ?? '',
      shopName: json['shop_name'] ?? '',
      status: json['status'] ?? '',
      paymentStatus: json['payment_status'] ?? '',
      createdAt: _parseDate(json['created_at'] as String?),
      updatedAt: _parseDate(json['updated_at'] as String?),
      items: items,
      taxableTotal: _parseDouble(json['taxable_total']),
      gst: _parseDouble(json['gst']),
      deliveryCharge: _parseDouble(json['delivery_charge']),
      totalPrice: _parseDouble(json['total_price']),
      deliveryAddressDetails: json['delivery_address_details'] is Map ? Map<String, dynamic>.from(json['delivery_address_details']) : null,
    );
  }
}
