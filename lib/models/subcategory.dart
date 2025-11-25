class Subcategory {
  final int id;
  final String name;
  final String image;

  Subcategory({
    required this.id,
    required this.name,
    required this.image,
  });

  factory Subcategory.fromJson(Map<String, dynamic> json) {
    print("🧩 Parsing Subcategory: $json"); // optional debug
    return Subcategory(
      id: json['id'],
      name: json['name'] ?? '',
      image: json['image'] ?? 'https://via.placeholder.com/150',
    );
  }
}

