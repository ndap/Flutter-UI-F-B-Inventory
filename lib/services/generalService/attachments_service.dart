import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../config/api.dart';
import '../user/auth_service.dart';

class AttachmentUploadResult {
  final String? attachmentId;
  final String? attachmentName;
  final String? attachmentUrl;
  final bool success;
  final String? message;

  AttachmentUploadResult({
    required this.success,
    this.attachmentId,
    this.attachmentName,
    this.attachmentUrl,
    this.message,
  });
}

class AttachmentsService {
  static const String _baseUrl = Api.baseUrl;
  static const Duration _timeout = Duration(seconds: 20);

  static Map<String, String> _getHeaders(String token) {
    return {'Accept': 'application/json', 'Authorization': 'Bearer $token'};
  }

  static AttachmentUploadResult _createErrorResult(String message) {
    return AttachmentUploadResult(success: false, message: message);
  }

  static AttachmentUploadResult _createSuccessResult(
    Map<String, dynamic> data,
    String? message,
  ) {
    return AttachmentUploadResult(
      success: true,
      attachmentId: data['attachment_id']?.toString() ?? data['id']?.toString(),
      attachmentName:
          data['attachment_name']?.toString() ?? data['name']?.toString(),
      attachmentUrl:
          data['attachment_url']?.toString() ?? data['url']?.toString(),
      message: message,
    );
  }

  static Future<AttachmentUploadResult> upload({
    required Uint8List? webBytes,
    required String? webFilename,
    required File? file,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        return _createErrorResult('Token tidak ditemukan');
      }

      final uri = Uri.parse('$_baseUrl/attachments/add');
      final req = http.MultipartRequest('POST', uri);
      req.headers.addAll(_getHeaders(token));

      if (kIsWeb && webBytes != null) {
        req.files.add(
          http.MultipartFile.fromBytes(
            'file',
            webBytes,
            filename:
                webFilename ??
                'attachment_${DateTime.now().millisecondsSinceEpoch}.bin',
          ),
        );
      } else if (!kIsWeb && file != null) {
        req.files.add(await http.MultipartFile.fromPath('file', file.path));
      } else {
        return _createErrorResult('File tidak valid');
      }

      final streamed = await req.send().timeout(_timeout);
      final res = await http.Response.fromStream(streamed);

      if (res.statusCode == 200 || res.statusCode == 201) {
        final body = jsonDecode(res.body);
        final data = body['data'] is Map<String, dynamic>
            ? body['data'] as Map<String, dynamic>
            : body;
        return _createSuccessResult(data, body['message']?.toString());
      } else {
        final errorBody = jsonDecode(res.body);
        return _createErrorResult(
          errorBody['message']?.toString() ??
              'Internet tidak stabil mohon coba lagi',
        );
      }
    } catch (e) {
      return _createErrorResult('Internet tidak stabil mohon coba lagi');
    }
  }

  static String resolveUrl(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    return '${Api.baseUrl}/storage/$raw';
  }
}
