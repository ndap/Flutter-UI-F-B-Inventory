class Area {
  final String areaId;
  final String areaName;
  final bool isActive;
  final String? createdAt;
  final String? updatedAt;
  final List<Map<String, dynamic>>? storeLocations;

  Area({
    required this.areaId,
    required this.areaName,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
    this.storeLocations,
  });

  factory Area.fromJson(Map<String, dynamic> json) {
    return Area(
      areaId: json['area_id']?.toString() ?? '',
      areaName: json['area_name']?.toString() ?? '',
      isActive: json['isActive'] == true || json['isActive'] == 1,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      storeLocations: json['store_location'] != null
          ? (json['store_location'] as List)
                .map((item) => item as Map<String, dynamic>)
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'area_id': areaId,
      'area_name': areaName,
      'isActive': isActive,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'store_location': storeLocations,
    };
  }

  // Method untuk membuat copy dengan perubahan tertentu
  Area copyWith({
    String? areaId,
    String? areaName,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
    List<Map<String, dynamic>>? storeLocations,
  }) {
    return Area(
      areaId: areaId ?? this.areaId,
      areaName: areaName ?? this.areaName,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      storeLocations: storeLocations ?? this.storeLocations,
    );
  }

  @override
  String toString() {
    return 'Area(areaId: $areaId, areaName: $areaName, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Area && other.areaId == areaId;
  }

  @override
  int get hashCode => areaId.hashCode;
}
