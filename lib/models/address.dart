class Address {
  final int id;
  final String addressLine;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final bool isDefault;
  final double? latitude;
  final double? longitude;

  Address({
    required this.id,
    required this.addressLine,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    required this.isDefault,
    this.latitude,
    this.longitude,
  });

  // -------- SAFE PARSER --------
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;

    if (value is double) return value;

    if (value is int) return value.toDouble();

    if (value is String) return double.tryParse(value);

    return null;
  }

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json["id"],
      addressLine: json["address_line"] ?? "",
      city: json["city"] ?? "",
      state: json["state"] ?? "",
      postalCode: json["postal_code"] ?? "",
      country: json["country"] ?? "",
      isDefault: json["is_default"] ?? false,
      latitude: _parseDouble(json["latitude"]),
      longitude: _parseDouble(json["longitude"]),
    );
  }
}
