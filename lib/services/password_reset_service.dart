import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/password_reset.dart';
import '../api.dart';

class PasswordResetService {
  // Method untuk forgot password
  static Future<ForgotPasswordResponse> forgotPassword({
    required String email,
  }) async {
    try {
      final request = ForgotPasswordRequest(email: email);

      final response = await http.post(
        Uri.parse('${Api.baseUrl}/forgot-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(request.toJson()),
      );

      print('Forgot Password Response Status: ${response.statusCode}');
      print('Forgot Password Response Body: ${response.body}');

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
          message: responseData['message'] ?? 'Terjadi kesalahan saat mengirim email reset password',
        );
      }
    } catch (e) {
      print('Forgot Password Error: $e');
      return ForgotPasswordResponse(
        status: false,
        message: 'Terjadi kesalahan koneksi. Silakan coba lagi.',
      );
    }
  }

  // Method untuk reset password
  static Future<ResetPasswordResponse> resetPassword({
    required String email,
    required String token, // Ubah dari int ke String
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final request = ResetPasswordRequest(
        email: email,
        token: token, // Langsung kirim sebagai string
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      final response = await http.post(
        Uri.parse('${Api.baseUrl}/reset-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(request.toJson()),
      );

      print('Reset Password Response Status: ${response.statusCode}');
      print('Reset Password Response Body: ${response.body}');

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
          message: responseData['message'] ?? 'Terjadi kesalahan saat reset password',
        );
      }
    } catch (e) {
      print('Reset Password Error: $e');
      return ResetPasswordResponse(
        status: false,
        message: 'Terjadi kesalahan koneksi. Silakan coba lagi.',
      );
    }
  }

  // Method untuk validasi email
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Method untuk validasi token (6 digits sesuai backend)
  static bool isValidToken(String token) {
    return RegExp(r'^[0-9]{6}$').hasMatch(token);
  }

  // Method untuk validasi password strength (minimal 8 karakter sesuai backend)
  static bool isValidPassword(String password) {
    return password.length >= 8;
  }

  // Method untuk validasi password confirmation
  static bool isPasswordConfirmed(String password, String confirmation) {
    return password == confirmation;
  }
}
