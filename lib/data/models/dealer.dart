class Dealer {
  final String id; // Firebase User UID
  final String name;
  final String shopName;
  final String shopAddress;
  final double latitude;
  final double longitude;
  final String profileImagePath;

  Dealer({
    required this.id,
    required this.name,
    required this.shopName,
    required this.shopAddress,
    required this.latitude,
    required this.longitude,
    required this.profileImagePath,
  });

  factory Dealer.fromMap(Map<String, dynamic> map) {
    return Dealer(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      shopName: map['shopName'] as String? ?? 'N/A',
      shopAddress: map['shopAddress'] as String? ?? 'N/A',
      latitude: (map['latitude'] as num? ?? 0.0).toDouble(),
      longitude: (map['longitude'] as num? ?? 0.0).toDouble(),
      profileImagePath: map['profileImagePath'] as String? ?? 'assets/user.jpg',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'shopName': shopName,
      'shopAddress': shopAddress,
      'latitude': latitude,
      'longitude': longitude,
      'profileImagePath': profileImagePath,
    };
  }
}