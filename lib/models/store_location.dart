class StoreLocation {
  final String storeLocationId;
  final String storeName;
  final String? storeAddress;
  final String? areaId;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;
  final Map<String, dynamic>? area;

  StoreLocation({
    required this.storeLocationId,
    required this.storeName,
    this.storeAddress,
    this.areaId,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
    this.area,
  });

  factory StoreLocation.fromJson(Map<String, dynamic> json) {
    return StoreLocation(
      storeLocationId: json['store_location_id']?.toString() ?? '',
      storeName: json['store_name']?.toString() ?? '',
      storeAddress: json['store_address']?.toString(),
      areaId: json['area_id']?.toString(),
      isActive: json['isActive'] == true || json['isActive'] == 1,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      area: json['area'] is Map ? json['area'] as Map<String, dynamic>? : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'store_location_id': storeLocationId,
      'store_name': storeName,
      'store_address': storeAddress,
      'area_id': areaId,
      'isActive': isActive,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'area': area,
    };
  }

  // Method untuk membuat copy dengan perubahan tertentu
  StoreLocation copyWith({
    String? storeLocationId,
    String? storeName,
    String? storeAddress,
    String? areaId,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
    Map<String, dynamic>? area,
  }) {
    return StoreLocation(
      storeLocationId: storeLocationId ?? this.storeLocationId,
      storeName: storeName ?? this.storeName,
      storeAddress: storeAddress ?? this.storeAddress,
      areaId: areaId ?? this.areaId,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      area: area ?? this.area,
    );
  }

  @override
  String toString() {
    return 'StoreLocation(storeLocationId: $storeLocationId, storeName: $storeName, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StoreLocation && other.storeLocationId == storeLocationId;
  }

  @override
  int get hashCode => storeLocationId.hashCode;
}
