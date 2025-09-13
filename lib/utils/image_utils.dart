import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

class ImageUtils {
  static const int maxFileSizeBytes = 1024 * 1024;
  static const int maxImageDimension = 512;
  static const int quality = 85;

  static bool isValidFileSize(int fileSizeBytes) {
    return fileSizeBytes <= maxFileSizeBytes;
  }

  static String getFileSizeString(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  static bool isValidImageDimensions(int width, int height) {
    return width <= maxImageDimension && height <= maxImageDimension;
  }

  static Future<Map<String, int>> getImageDimensions(XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image != null) {
        return {'width': image.width, 'height': image.height};
      } else {}
    } catch (e) {
      return {'width': 0, 'height': 0};
    }
    return {'width': 0, 'height': 0};
  }

  static Future<Uint8List> compressAndResizeImage(XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final originalSize = bytes.length;

      final image = img.decodeImage(bytes);
      if (image == null) {
        throw Exception('Failed to decode image');
      }

      final needsResize =
          image.width > maxImageDimension || image.height > maxImageDimension;

      img.Image processedImage = image;

      if (needsResize) {
        double aspectRatio = image.width / image.height;
        int newWidth, newHeight;

        if (image.width > image.height) {
          newWidth = maxImageDimension;
          newHeight = (maxImageDimension / aspectRatio).round();
        } else {
          newHeight = maxImageDimension;
          newWidth = (maxImageDimension * aspectRatio).round();
        }

        processedImage = img.copyResize(
          image,
          width: newWidth,
          height: newHeight,
          interpolation: img.Interpolation.linear,
        );
      }

      final jpegBytes = img.encodeJpg(processedImage, quality: quality);
      final compressedSize = jpegBytes.length;

      if (!isValidFileSize(compressedSize)) {
        throw Exception(
          'Image still too large after compression. Please try a smaller image.',
        );
      }

      return Uint8List.fromList(jpegBytes);
    } catch (e) {
      return Uint8List.fromList([]);
    }
  }

  static Future<Map<String, dynamic>> validateImageForUpload(
    XFile imageFile,
  ) async {
    try {
      final fileSize = await imageFile.length();

      if (!isValidFileSize(fileSize)) {
        return {
          'valid': false,
          'error':
              'File size too large. Maximum allowed: ${getFileSizeString(maxFileSizeBytes)}',
          'currentSize': getFileSizeString(fileSize),
        };
      }

      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        return {
          'valid': false,
          'error':
              'Invalid image format or corrupted file. Please use JPEG, PNG, GIF, or WebP format.',
        };
      }

      if (!isValidImageDimensions(image.width, image.height)) {
        return {
          'valid': false,
          'error':
              'Image dimensions too large. Maximum allowed: ${maxImageDimension}x${maxImageDimension}',
          'currentDimensions': '${image.width}x${image.height}',
        };
      }

      final extension = imageFile.path.split('.').last.toLowerCase();
      final allowedExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp'];

      return {
        'valid': true,
        'fileSize': getFileSizeString(fileSize),
        'dimensions': '${image.width}x${image.height}',
        'extension': extension,
        'format': _getImageFormat(image),
      };
    } catch (e) {
      return {'valid': false, 'error': 'Error validating image: $e'};
    }
  }

  static String _getImageFormat(img.Image image) {
    return 'JPEG';
  }

  static Future<Uint8List?> createImagePreview(
    XFile imageFile, {
    int maxDimension = 200,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return null;

      final previewImage = img.copyResize(
        image,
        width: image.width > image.height ? maxDimension : null,
        height: image.height > image.width ? maxDimension : null,
        interpolation: img.Interpolation.linear,
      );

      return Uint8List.fromList(img.encodeJpg(previewImage, quality: 80));
    } catch (e) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> getImageInfo(XFile imageFile) async {
    try {
      final fileSize = await imageFile.length();
      final dimensions = await getImageDimensions(imageFile);
      final extension = imageFile.path.split('.').last.toLowerCase();

      final isValidSize = isValidFileSize(fileSize);
      final isValidDimensions =
          dimensions['width']! > 0 &&
          dimensions['height']! > 0 &&
          isValidImageDimensions(dimensions['width']!, dimensions['height']!);

      return {
        'fileSize': getFileSizeString(fileSize),
        'dimensions': '${dimensions['width']}x${dimensions['height']}',
        'extension': extension.toUpperCase(),
        'isValidSize': isValidSize,
        'isValidDimensions': isValidDimensions,
        'isValidFormat': dimensions['width']! > 0 && dimensions['height']! > 0,
      };
    } catch (e) {
      return {
        'error': 'Error getting image info: $e',
        'fileSize': 'Unknown',
        'dimensions': 'Unknown',
        'extension': 'Unknown',
        'isValidSize': false,
        'isValidDimensions': false,
        'isValidFormat': false,
      };
    }
  }
}
