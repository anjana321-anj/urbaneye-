class PendingReport {
  final String id;
  final String category;
  final String subCategory;
  final String description;
  final double? latitude;
  final double? longitude;
  final String address;
  final int? ward;
  final bool isAnonymous;
  final DateTime createdAt;

  PendingReport({
    required this.id,
    required this.category,
    required this.subCategory,
    required this.description,
    this.latitude,
    this.longitude,
    required this.address,
    this.ward,
    required this.isAnonymous,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'category': category,
        'subCategory': subCategory,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'address': address,
        'ward': ward,
        'isAnonymous': isAnonymous,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PendingReport.fromMap(Map<String, dynamic> map) => PendingReport(
        id: map['id'] ?? '',
        category: map['category'] ?? '',
        subCategory: map['subCategory'] ?? '',
        description: map['description'] ?? '',
        latitude: map['latitude'] as double?,
        longitude: map['longitude'] as double?,
        address: map['address'] ?? '',
        ward: map['ward'] as int?,
        isAnonymous: map['isAnonymous'] ?? false,
        createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      );
}
