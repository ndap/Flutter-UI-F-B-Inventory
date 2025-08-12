class ForgotPasswordRequest {
  final String email;

  ForgotPasswordRequest({required this.email});

  Map<String, dynamic> toJson() {
    return {'email': email};
  }
}

class ForgotPasswordResponse {
  final bool status;
  final String message;

  ForgotPasswordResponse({required this.status, required this.message});

  factory ForgotPasswordResponse.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
    );
  }
}

class ResetPasswordRequest {
  final String email;
  final String token; // Ubah dari int ke String
  final String password;
  final String passwordConfirmation;

  ResetPasswordRequest({
    required this.email,
    required this.token,
    required this.password,
    required this.passwordConfirmation,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'token': token, // Kirim sebagai string
      'password': password,
      'password_confirmation': passwordConfirmation,
    };
  }
}

class ResetPasswordResponse {
  final bool status;
  final String message;

  ResetPasswordResponse({required this.status, required this.message});

  factory ResetPasswordResponse.fromJson(Map<String, dynamic> json) {
    return ResetPasswordResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
    );
  }
}

class VerifyTokenResponse {
  final bool status;
  final String message;

  VerifyTokenResponse({
    required this.status,
    required this.message,
  });

  factory VerifyTokenResponse.fromJson(Map<String, dynamic> json) {
    return VerifyTokenResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
    );
  }
}
