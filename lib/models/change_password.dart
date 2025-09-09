/// Model untuk request change password
class ChangePasswordRequest {
  final String currentPassword;
  final String newPassword;
  final String confirmPassword;

  ChangePasswordRequest({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  /// Convert ke JSON untuk dikirim ke API
  Map<String, dynamic> toJson() {
    return {
      'current_password': currentPassword,
      'new_password': newPassword,
      'confirm_password': confirmPassword,
    };
  }
}

/// Model untuk response change password
class ChangePasswordResponse {
  final bool success;
  final String message;
  final Map<String, dynamic>? errors;

  ChangePasswordResponse({
    required this.success,
    required this.message,
    this.errors,
  });

  /// Convert dari JSON response API
  factory ChangePasswordResponse.fromJson(Map<String, dynamic> json) {
    return ChangePasswordResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      errors: json['errors'],
    );
  }
}
