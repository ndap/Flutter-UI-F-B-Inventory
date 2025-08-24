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
  final Map<String, dynamic>? area;
  final Map<String, dynamic>? storeLocation;
  final Map<String, dynamic>? position;
  final Map<String, dynamic>? userApprover;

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
    this.area,
    this.storeLocation,
    this.position,
    this.userApprover,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      employeeId: json['employee_id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString(),
      photoProfile: json['photo_profile']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      approvedId: json['approved_id']?.toString(),
      approvedAt: json['approved_at'] != null
          ? DateTime.parse(json['approved_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      positionId: json['position'] is Map
          ? json['position']['position_id']?.toString()
          : json['position_id']?.toString(),
      storeLocationId: json['store_location'] is Map
          ? json['store_location']['store_location_id']?.toString()
          : json['store_location_id']?.toString(),
      areaId: json['area'] is Map
          ? json['area']['area_id']?.toString()
          : json['area_id']?.toString(),
      isActive: json['isActive'] is int
          ? json['isActive']
          : (json['isActive'] == true ? 1 : 0),
      area: json['area'] is Map ? json['area'] as Map<String, dynamic>? : null,
      storeLocation: json['store_location'] is Map
          ? json['store_location'] as Map<String, dynamic>?
          : null,
      position: json['position'] is Map
          ? json['position'] as Map<String, dynamic>?
          : null,
      userApprover: json['user_approver'] as Map<String, dynamic>?,
    );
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
      'area': area,
      'store_location': storeLocation,
      'position': position,
      'user_approver': userApprover,
    };
  }

  // Helper methods
  String get displayName => fullName;

  String get initials {
    final names = fullName.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    } else if (names.isNotEmpty) {
      return names[0].substring(0, names[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'U';
  }

  String get statusText => isActive == 1 ? 'approved' : 'pending';

  String get positionName => position?['position_name'] ?? 'Unknown Position';

  String get outletName {
    if (storeLocation != null && storeLocation!['store_name'] != null) {
      return storeLocation!['store_name'];
    }
    if (area != null && area!['area_name'] != null) {
      return area!['area_name'];
    }
    return 'Unknown Store Location';
  }

  String get registeredDate {
    if (createdAt != null) {
      return '${createdAt!.year}-${createdAt!.month.toString().padLeft(2, '0')}-${createdAt!.day.toString().padLeft(2, '0')}';
    }
    return 'Unknown';
  }

  // Convert to the format expected by the existing UI
  Map<String, dynamic> toDisplayMap() {
    return {
      'id': employeeId,
      'name': fullName,
      'email': email,
      'phone': phone ?? '',
      'position': positionName,
      'outlet': outletName,
      'status': statusText,
      'registeredDate': registeredDate,
      'avatar': initials,
      'isActive': isActive,
      'area': area, // Add area data for detailed display
      'position_id': positionId,
      'store_location_id': storeLocationId,
      'area_id': areaId,
    };
  }
}
