// models/order_item.dart
class OrderItem {
  final int id;
  final int shopItem;
  final String shopItemName;
  final int quantity;
  final double price;
  final double taxableAmount;
  final double gst;
  final double subtotal;

  OrderItem({
    required this.id,
    required this.shopItem,
    required this.shopItemName,
    required this.quantity,
    required this.price,
    required this.taxableAmount,
    required this.gst,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    double _parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      if (v is String) return double.tryParse(v) ?? 0.0;
      return 0.0;
    }

    return OrderItem(
      id: json['id'],
      shopItem: json['shop_item'] ?? 0,
      shopItemName: json['shop_item_name'] ?? '',
      quantity: json['quantity'] ?? 0,
      price: _parseDouble(json['price']),
      taxableAmount: _parseDouble(json['taxable_amount']),
      gst: _parseDouble(json['gst']),
      subtotal: json['subtotal'] is num ? (json['subtotal'] as num).toDouble() : _parseDouble(json['subtotal']),
    );
  }
}
