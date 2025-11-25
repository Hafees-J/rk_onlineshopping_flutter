class Shop {
  final int id;
  final String name;
  final String image;
  final String address;

  Shop({
    required this.id,
    required this.name,
    required this.image,
    required this.address,
  });

  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: json['id'],
      name: json['branch_name'] ?? json['name'] ?? '',
      image: json['image'] ?? 'https://via.placeholder.com/150',
      address: json['address'] ?? '',
    );
  }
}
