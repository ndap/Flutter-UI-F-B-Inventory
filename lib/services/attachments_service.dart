import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../api.dart';
import 'authService/auth_service.dart';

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

  static Future<AttachmentUploadResult> upload({
    required Uint8List? webBytes,
    required String? webFilename,
    required File? file,
  }) async {
    try {
      final token = await AuthService.getValidToken();
      if (token == null) {
        return AttachmentUploadResult(
          success: false,
          message: 'Token tidak ditemukan',
        );
      }

      // Coba POST ke /attachments/add, jika gagal 404/405, coba /attachments
      final candidates = <Uri>[
        Uri.parse('$_baseUrl/attachments/add'),
        Uri.parse('$_baseUrl/attachments'),
      ];

      http.Response? lastResponse;
      for (final uri in candidates) {
        try {
          final req = http.MultipartRequest('POST', uri);
          req.headers.addAll({
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          });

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
            return AttachmentUploadResult(
              success: false,
              message: 'File tidak valid',
            );
          }

          final streamed = await req.send().timeout(_timeout);
          final res = await http.Response.fromStream(streamed);
          lastResponse = res;
          if (res.statusCode == 200 || res.statusCode == 201) {
            final body = jsonDecode(res.body);
            final data = body['data'] is Map<String, dynamic>
                ? body['data'] as Map<String, dynamic>
                : body;
            return AttachmentUploadResult(
              success: true,
              attachmentId:
                  data['attachment_id']?.toString() ?? data['id']?.toString(),
              attachmentName:
                  data['attachment_name']?.toString() ??
                  data['name']?.toString(),
              attachmentUrl:
                  data['attachment_url']?.toString() ?? data['url']?.toString(),
              message: body['message']?.toString(),
            );
          }
        } catch (_) {
          // coba endpoint berikutnya
          continue;
        }
      }

      final msg = lastResponse != null
          ? (jsonDecode(lastResponse.body)['message']?.toString() ??
                'Gagal upload attachment')
          : 'Gagal upload attachment';
      return AttachmentUploadResult(success: false, message: msg);
    } catch (e) {
      return AttachmentUploadResult(success: false, message: e.toString());
    }
  }

  static String resolveUrl(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    return 'http://192.168.1.10:8000/storage/$raw';
  }
}
