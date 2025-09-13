import 'dart:convert';
import '../../models/password_reset.dart';
import '../../utils/http_client_optimizer.dart';

class PasswordResetService {
  static Future<ForgotPasswordResponse> forgotPassword({
    required String email,
  }) async {
    try {
      final request = ForgotPasswordRequest(email: email);

      final response = await HttpClientOptimizer.makeRequest(
        'POST',
        '/forgot-password',
        body: jsonEncode(request.toJson()),
        requireAuth: false,
        enableDeduplication: false,
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ForgotPasswordResponse.fromJson(responseData);
      } else if (response.statusCode == 422) {
        return ForgotPasswordResponse(
          status: false,
          message: responseData['message'] ?? 'Validation error',
        );
      } else {
        return ForgotPasswordResponse(
          status: false,
          message:
              responseData['message'] ??
              'Terjadi kesalahan saat mengirim email reset password',
        );
      }
    } catch (e) {
      return ForgotPasswordResponse(
        status: false,
        message: 'Terjadi kesalahan koneksi. Silakan coba lagi.',
      );
    }
  }

  static Future<ResetPasswordResponse> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final request = ResetPasswordRequest(
        email: email,
        token: token,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      final response = await HttpClientOptimizer.makeRequest(
        'POST',
        '/reset-password',
        body: jsonEncode(request.toJson()),
        requireAuth: false,
        enableDeduplication: false,
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return ResetPasswordResponse.fromJson(responseData);
      } else if (response.statusCode == 422) {
        return ResetPasswordResponse(
          status: false,
          message: responseData['message'] ?? 'Validation error',
        );
      } else if (response.statusCode == 400) {
        return ResetPasswordResponse(
          status: false,
          message: responseData['message'] ?? 'Invalid or expired token',
        );
      } else {
        return ResetPasswordResponse(
          status: false,
          message:
              responseData['message'] ??
              'Terjadi kesalahan saat reset password',
        );
      }
    } catch (e) {
      return ResetPasswordResponse(
        status: false,
        message: 'Terjadi kesalahan koneksi. Silakan coba lagi.',
      );
    }
  }

  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  static bool isValidToken(String token) {
    return RegExp(r'^[0-9]{6}$').hasMatch(token);
  }

  static bool isValidPassword(String password) {
    return password.length >= 8;
  }

  static bool isPasswordConfirmed(String password, String confirmation) {
    return password == confirmation;
  }

  static Future<VerifyTokenResponse> verifyToken({
    required String email,
    required String token,
  }) async {
    try {
      final request = {'email': email, 'token': token};

      final response = await HttpClientOptimizer.makeRequest(
        'POST',
        '/verify-token',
        body: jsonEncode(request),
        requireAuth: false,
        enableDeduplication: false,
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return VerifyTokenResponse(
          status: responseData['status'] ?? false,
          message: responseData['message'] ?? 'Token verified successfully',
        );
      } else if (response.statusCode == 422) {
        return VerifyTokenResponse(
          status: false,
          message: responseData['message'] ?? 'Validation error',
        );
      } else if (response.statusCode == 400) {
        return VerifyTokenResponse(
          status: false,
          message: responseData['message'] ?? 'Invalid or expired token',
        );
      } else {
        return VerifyTokenResponse(
          status: false,
          message:
              responseData['message'] ??
              'Terjadi kesalahan saat verifikasi token',
        );
      }
    } catch (e) {
      return VerifyTokenResponse(
        status: false,
        message: 'Terjadi kesalahan koneksi. Silakan coba lagi.',
      );
    }
  }
}
