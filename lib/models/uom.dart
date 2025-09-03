class UomModel {
  final String uomId;
  final String uomName;
  final bool? isActive;
  final String? createdAt;
  final String? updatedAt;

  UomModel({
    required this.uomId,
    required this.uomName,
    this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory UomModel.fromJson(Map<String, dynamic> json) {
    return UomModel(
      uomId: json['uom_id']?.toString() ?? '',
      uomName: json['uom_name']?.toString() ?? '',
      isActive: json['isActive'] is bool
          ? json['isActive']
          : (json['isActive']?.toString().toLowerCase() == 'true' ||
                json['isActive'] == 1),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uom_id': uomId,
      'uom_name': uomName,
      if (isActive != null) 'isActive': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }

  UomModel copyWith({
    String? uomId,
    String? uomName,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) {
    return UomModel(
      uomId: uomId ?? this.uomId,
      uomName: uomName ?? this.uomName,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
