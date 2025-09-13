class User {
  final String employeeId;
  final String fullName;
  final String email;
  final String? phone;
  final String? photoProfile;
  final DateTime? createdAt;
  final String? approvedId;
  final DateTime? approvedAt;
  final DateTime? updatedAt;
  final String? positionId;
  final String? storeLocationId;
  final String? areaId;
  final int isActive;
  final String? status;
  final Map<String, dynamic>? area;
  final Map<String, dynamic>? storeLocation;
  final Map<String, dynamic>? position;
  final Map<String, dynamic>? userApprover;

  String? _cachedInitials;
  String? _cachedDisplayName;
  String? _cachedStatusText;
  String? _cachedPositionName;
  String? _cachedOutletName;
  String? _cachedRegisteredDate;

  User({
    required this.employeeId,
    required this.fullName,
    required this.email,
    this.phone,
    this.photoProfile,
    this.createdAt,
    this.approvedId,
    this.approvedAt,
    this.updatedAt,
    this.positionId,
    this.storeLocationId,
    this.areaId,
    required this.isActive,
    this.status,
    this.area,
    this.storeLocation,
    this.position,
    this.userApprover,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    try {
      DateTime? createdAt;
      DateTime? approvedAt;
      DateTime? updatedAt;

      try {
        createdAt = json['created_at'] != null
            ? DateTime.parse(json['created_at'])
            : null;
      } catch (e) {
        print('Error parsing createdAt: $e');
      }

      try {
        approvedAt = json['approved_at'] != null
            ? DateTime.parse(json['approved_at'])
            : null;
      } catch (e) {
        print('Error parsing approvedAt: $e');
      }

      try {
        updatedAt = json['updated_at'] != null
            ? DateTime.parse(json['updated_at'])
            : null;
      } catch (e) {
        print('Error parsing updatedAt: $e');
      }

      String? positionId;
      String? storeLocationId;
      String? areaId;

      if (json['position'] is Map && json['position']['position_id'] != null) {
        positionId = json['position']['position_id'].toString();
      } else if (json['position_id'] != null) {
        positionId = json['position_id'].toString();
      }

      if (json['store_location'] is Map &&
          json['store_location']['store_location_id'] != null) {
        storeLocationId = json['store_location']['store_location_id']
            .toString();
      } else if (json['store_location_id'] != null) {
        storeLocationId = json['store_location_id'].toString();
      }

      if (json['area'] is Map && json['area']['area_id'] != null) {
        areaId = json['area']['area_id'].toString();
      } else if (json['area_id'] != null) {
        areaId = json['area_id'].toString();
      }

      int isActive = 0;
      if (json['isActive'] != null) {
        if (json['isActive'] is int) {
          isActive = json['isActive'];
        } else if (json['isActive'] is bool) {
          isActive = json['isActive'] ? 1 : 0;
        } else if (json['isActive'] is String) {
          if (json['isActive'] == '1') {
            isActive = 1;
          } else if (json['isActive'] == '0') {
            isActive = 0;
          } else {
            isActive = json['isActive'].toLowerCase() == 'true' ? 1 : 0;
          }
        }
      }

      final fullName = json['full_name']?.toString() ?? '';

      return User(
        employeeId: json['employee_id']?.toString() ?? '',
        fullName: fullName,
        email: json['email']?.toString() ?? '',
        phone: json['phone']?.toString(),
        photoProfile: json['photo_profile']?.toString(),
        createdAt: createdAt,
        approvedId: json['approved_id']?.toString(),
        approvedAt: approvedAt,
        updatedAt: updatedAt,
        positionId: positionId,
        storeLocationId: storeLocationId,
        areaId: areaId,
        isActive: isActive,
        status: json['status']?.toString(),
        area: json['area'] is Map
            ? Map<String, dynamic>.from(json['area'])
            : null,
        storeLocation: json['store_location'] is Map
            ? Map<String, dynamic>.from(json['store_location'])
            : null,
        position: json['position'] is Map
            ? Map<String, dynamic>.from(json['position'])
            : null,
        userApprover: json['user_approver'] is Map
            ? Map<String, dynamic>.from(json['user_approver'])
            : null,
      );
    } catch (e) {
      return User(
        employeeId: json['employee_id']?.toString() ?? '',
        fullName: json['full_name']?.toString() ?? 'Unknown User',
        email: json['email']?.toString() ?? '',
        isActive: 0,
        status: 'pending',
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'employee_id': employeeId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'photo_profile': photoProfile,
      'created_at': createdAt?.toIso8601String(),
      'approved_id': approvedId,
      'approved_at': approvedAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'position_id': positionId,
      'store_location_id': storeLocationId,
      'area_id': areaId,
      'isActive': isActive,
      'status': status,
      'area': area,
      'store_location': storeLocation,
      'position': position,
      'user_approver': userApprover,
    };
  }

  String get displayName {
    _cachedDisplayName ??= fullName;
    return _cachedDisplayName!;
  }

  String get initials {
    if (_cachedInitials != null) return _cachedInitials!;

    final names = fullName
        .trim()
        .split(' ')
        .where((name) => name.isNotEmpty)
        .toList();

    if (names.length >= 2) {
      _cachedInitials = '${names[0][0]}${names[1][0]}'.toUpperCase();
    } else if (names.isNotEmpty) {
      final name = names[0];
      _cachedInitials = name.length >= 2
          ? name.substring(0, 2).toUpperCase()
          : name.toUpperCase();
    } else {
      _cachedInitials = 'U';
    }

    return _cachedInitials!;
  }

  String get statusText {
    if (_cachedStatusText != null) return _cachedStatusText!;

    if (status != null && status!.isNotEmpty) {
      _cachedStatusText = status!;
    } else {
      if (isActive == 1) {
        _cachedStatusText = 'approved';
      } else if (isActive == 0 && approvedAt != null) {
        _cachedStatusText = 'inactive';
      } else {
        _cachedStatusText = 'pending';
      }
    }

    return _cachedStatusText!;
  }

  String get positionName {
    if (_cachedPositionName != null) return _cachedPositionName!;

    _cachedPositionName = position?['position_name'] ?? 'Unknown Position';
    return _cachedPositionName!;
  }

  String get outletName {
    if (_cachedOutletName != null) return _cachedOutletName!;

    if (storeLocation != null && storeLocation!['store_name'] != null) {
      _cachedOutletName = storeLocation!['store_name'];
    } else if (area != null && area!['area_name'] != null) {
      _cachedOutletName = area!['area_name'];
    } else {
      _cachedOutletName = 'Unknown Store Location';
    }

    return _cachedOutletName!;
  }

  String get registeredDate {
    if (_cachedRegisteredDate != null) return _cachedRegisteredDate!;

    if (createdAt != null) {
      final year = createdAt!.year.toString();
      final month = createdAt!.month.toString().padLeft(2, '0');
      final day = createdAt!.day.toString().padLeft(2, '0');
      _cachedRegisteredDate = '$year-$month-$day';
    } else {
      _cachedRegisteredDate = 'Unknown';
    }

    return _cachedRegisteredDate!;
  }

  Map<String, dynamic> toDisplayMap() {
    return {
      'id': employeeId,
      'name': displayName,
      'email': email,
      'phone': phone ?? '',
      'position': positionName,
      'outlet': outletName,
      'status': statusText,
      'registeredDate': registeredDate,
      'avatar': initials,
      'isActive': isActive,
      'rawStatus': status,
      'area': area,
      'position_id': positionId,
      'store_location_id': storeLocationId,
      'area_id': areaId,
    };
  }

  void clearCache() {
    _cachedInitials = null;
    _cachedDisplayName = null;
    _cachedStatusText = null;
    _cachedPositionName = null;
    _cachedOutletName = null;
    _cachedRegisteredDate = null;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.employeeId == employeeId;
  }

  @override
  int get hashCode => employeeId.hashCode;

  @override
  String toString() {
    return 'User(employeeId: $employeeId, fullName: $fullName, email: $email)';
  }
}
