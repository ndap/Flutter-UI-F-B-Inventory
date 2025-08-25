class StoreLocation {
  final String storeLocationId;
  final String storeName;
  final String? storeAddress;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  
  StoreLocation({
    required this.storeLocationId,
    required this.storeName,
    this.storeAddress,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  
  factory StoreLocation.fromJson(Map<String, dynamic> json) {
    return StoreLocation(
      storeLocationId: json['store_location_id'] ?? '',
      storeName: json['store_name'] ?? '',
      storeAddress: json['store_address'],
      isActive: json['isActive'] ?? true,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'store_location_id': storeLocationId,
      'store_name': storeName,
      'store_address': storeAddress,
      'isActive': isActive,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}