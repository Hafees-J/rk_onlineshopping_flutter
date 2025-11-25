class CartItem {
  final int id;
  final int shopItem;          // shop_item
  final String shopItemName;   // shop_item_name
  final double price;
  final int quantity;

  final int shopId;            // shop_id
  final String shopName;       // shop_name
  final double? shopLat;       // shop_lat
  final double? shopLng;       // shop_lng

  final String? displayImage;

  CartItem({
    required this.id,
    required this.shopItem,
    required this.shopItemName,
    required this.price,
    required this.quantity,
    required this.shopId,
    required this.shopName,
    this.shopLat,
    this.shopLng,
    this.displayImage,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json["id"],
      shopItem: json["shop_item"],
      shopItemName: json["shop_item_name"] ?? "Unnamed Item",
      price: double.tryParse(json["price"].toString()) ?? 0.0,
      quantity: json["quantity"] ?? 1,

      shopId: json["shop_id"],
      shopName: json["shop_name"] ?? "",

      shopLat: json["shop_lat"] != null
          ? double.tryParse(json["shop_lat"].toString())
          : null,
      shopLng: json["shop_lng"] != null
          ? double.tryParse(json["shop_lng"].toString())
          : null,

      displayImage: json["display_image"],
    );
  }
}
