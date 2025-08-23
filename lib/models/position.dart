class Position {
  final String positionId;
  final String positionName;
  final int
  isActive; // Changed from bool to int (tinyint: 1 = active, 0 = inactive)
  final String? createdByUser;
  final DateTime? createdAt;
  final String? updatedByUser;
  final DateTime? updatedAt;
  final List<PositionRoleTrans>? positionRoleTrans;

  Position({
    required this.positionId,
    required this.positionName,
    required this.isActive,
    this.createdByUser,
    this.createdAt,
    this.updatedByUser,
    this.updatedAt,
    this.positionRoleTrans,
  });

  factory Position.fromJson(Map<String, dynamic> json) {
    // Handle different data types for isActive field
    int parseIsActive(dynamic value) {
      if (value is int) return value;
      if (value is bool) return value ? 1 : 0;
      if (value is String) {
        if (value.toLowerCase() == 'true' || value == '1') return 1;
        if (value.toLowerCase() == 'false' || value == '0') return 0;
        return 0; // default to inactive
      }
      return 0; // default to inactive
    }

    return Position(
      positionId: json['position_id']?.toString() ?? '',
      positionName: json['position_name']?.toString() ?? '',
      isActive: parseIsActive(json['isActive'] ?? json['is_active'] ?? 0),
      createdByUser: json['created_by_user']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedByUser: json['updated_by_user']?.toString(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      positionRoleTrans: json['position_role_trans'] != null
          ? (json['position_role_trans'] as List)
                .map((role) => PositionRoleTrans.fromJson(role))
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'position_id': positionId,
      'position_name': positionName,
      'isActive': isActive, // Send as int (1 or 0)
      'created_by_user': createdByUser,
      'created_at': createdAt?.toIso8601String(),
      'updated_by_user': updatedByUser,
      'updated_at': updatedAt?.toIso8601String(),
      'position_role_trans': positionRoleTrans
          ?.map((role) => role.toJson())
          .toList(),
    };
  }

  Position copyWith({
    String? positionId,
    String? positionName,
    int? isActive, // Changed from bool? to int?
    String? createdByUser,
    DateTime? createdAt,
    String? updatedByUser,
    DateTime? updatedAt,
    List<PositionRoleTrans>? positionRoleTrans,
  }) {
    return Position(
      positionId: positionId ?? this.positionId,
      positionName: positionName ?? this.positionName,
      isActive: isActive ?? this.isActive,
      createdByUser: createdByUser ?? this.createdByUser,
      createdAt: createdAt ?? this.createdAt,
      updatedByUser: updatedByUser ?? this.updatedByUser,
      updatedAt: updatedAt ?? this.updatedAt,
      positionRoleTrans: positionRoleTrans ?? this.positionRoleTrans,
    );
  }

  // Helper methods for backward compatibility
  bool get isActiveBool => isActive == 1;
  bool get isInactive => isActive == 0;

  @override
  String toString() {
    return 'Position(positionId: $positionId, positionName: $positionName, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Position && other.positionId == positionId;
  }

  @override
  int get hashCode => positionId.hashCode;
}

class PositionRoleTrans {
  final String positionId;
  final String roleId;
  final int
  isAllowed; // Changed from bool to int (tinyint: 1 = allowed, 0 = not allowed)
  final Role? role;

  PositionRoleTrans({
    required this.positionId,
    required this.roleId,
    required this.isAllowed,
    this.role,
  });

  factory PositionRoleTrans.fromJson(Map<String, dynamic> json) {
    // Handle different data types for isAllowed field
    int parseIsAllowed(dynamic value) {
      if (value is int) return value;
      if (value is bool) return value ? 1 : 0;
      if (value is String) {
        if (value.toLowerCase() == 'true' || value == '1') return 1;
        if (value.toLowerCase() == 'false' || value == '0') return 0;
        return 0; // default to not allowed
      }
      return 0; // default to not allowed
    }

    return PositionRoleTrans(
      positionId: json['position_id'] ?? '',
      roleId: json['role_id'] ?? '',
      isAllowed: parseIsAllowed(json['is_allowed'] ?? 0),
      role: json['role'] != null ? Role.fromJson(json['role']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'position_id': positionId,
      'role_id': roleId,
      'is_allowed': isAllowed, // Send as int (1 or 0)
      'role': role?.toJson(),
    };
  }

  // Helper methods for backward compatibility
  bool get isAllowedBool => isAllowed == 1;
}

class Role {
  final String roleId;
  final String roleName;

  Role({required this.roleId, required this.roleName});

  factory Role.fromJson(Map<String, dynamic> json) {
    // Try different possible field names
    String? roleId =
        json['role_id']?.toString() ??
        json['id']?.toString() ??
        json['roleId']?.toString() ??
        json['roleid']?.toString();

    String? roleName =
        json['role_name']?.toString() ??
        json['name']?.toString() ??
        json['roleName']?.toString() ??
        json['rolename']?.toString();

    // Validation: ensure we have valid data
    if (roleId == null || roleId.isEmpty) {
      roleId =
          'unknown_${DateTime.now().millisecondsSinceEpoch}'; // Generate fallback ID
    }

    if (roleName == null || roleName.isEmpty) {
      roleName = 'Unknown Role'; // Fallback name
    }

    return Role(roleId: roleId, roleName: roleName);
  }

  Map<String, dynamic> toJson() {
    return {'role_id': roleId, 'role_name': roleName};
  }

  // Helper methods
  String get displayName => roleName;

  @override
  String toString() {
    return 'Role(roleId: $roleId, roleName: $roleName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Role && other.roleId == roleId;
  }

  @override
  int get hashCode => roleId.hashCode;
}
