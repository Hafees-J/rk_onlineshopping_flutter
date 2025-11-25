class OrderSummary {
  final int id;
  final String shopName;
  final String status;
  final String paymentStatus;
  final double totalPrice;
  final double gst;
  final double deliveryCharge;
  final DateTime createdAt;

  OrderSummary({
    required this.id,
    required this.shopName,
    required this.status,
    required this.paymentStatus,
    required this.totalPrice,
    required this.gst,
    required this.deliveryCharge,
    required this.createdAt,
  });

  factory OrderSummary.fromJson(Map<String, dynamic> json) {
    return OrderSummary(
      id: json["id"],
      shopName: json["shop_name"] ?? "",
      status: json["status"] ?? "",
      paymentStatus: json["payment_status"] ?? "",
      totalPrice: double.tryParse(json["total_price"].toString()) ?? 0,
      gst: double.tryParse(json["gst"].toString()) ?? 0,
      deliveryCharge:
          double.tryParse(json["delivery_charge"].toString()) ?? 0,
      createdAt: DateTime.parse(json["created_at"]),
    );
  }
}
