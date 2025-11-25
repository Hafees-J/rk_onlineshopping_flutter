class ShopItem {
  final int id;
  final String itemName;
  final double totalAmount;
  final String displayImage;

  ShopItem({
    required this.id,
    required this.itemName,
    required this.totalAmount,
    required this.displayImage,
  });

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      id: json['id'],
      itemName: json['item_name'] ?? '',
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0.0,
      displayImage: json['display_image'] ?? 'https://via.placeholder.com/150',
    );
  }
}
