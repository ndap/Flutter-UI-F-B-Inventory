
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

/// Utility class for image processing and validation
class ImageUtils {
  static const int maxFileSizeBytes = 1024 * 1024; // 1MB
  static const int maxImageDimension = 512; // Max width/height
  static const int quality = 85; // JPEG quality (0-100)
  
  /// Validate image file size
  static bool isValidFileSize(int fileSizeBytes) {
    return fileSizeBytes <= maxFileSizeBytes;
  }
  
  /// Get file size in human readable format
  static String getFileSizeString(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  
  /// Validate image dimensions
  static bool isValidImageDimensions(int width, int height) {
    return width <= maxImageDimension && height <= maxImageDimension;
  }
  
  /// Get image dimensions from file
  static Future<Map<String, int>> getImageDimensions(XFile imageFile) async {
    try {
      debugPrint('ImageUtils: Getting dimensions for file: ${imageFile.path}');
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image != null) {
        debugPrint('ImageUtils: Dimensions: ${image.width}x${image.height}');
        return {
          'width': image.width,
          'height': image.height,
        };
      } else {
        debugPrint('ImageUtils: Failed to decode image');
      }
    } catch (e) {
      debugPrint('ImageUtils: Error getting image dimensions: $e');
    }
    return {'width': 0, 'height': 0};
  }
  
  /// Compress and resize image to meet requirements
  static Future<Uint8List> compressAndResizeImage(XFile imageFile) async {
    try {
      debugPrint('ImageUtils: Starting image compression and resizing...');
      
      // Read image bytes
      final bytes = await imageFile.readAsBytes();
      final originalSize = bytes.length;
      debugPrint('ImageUtils: Original size: ${getFileSizeString(originalSize)}');
      
      // Decode image
      final image = img.decodeImage(bytes);
      if (image == null) {
        throw Exception('Failed to decode image');
      }
      
      // Check if resizing is needed
      final needsResize = image.width > maxImageDimension || image.height > maxImageDimension;
      
      img.Image processedImage = image;
      
      if (needsResize) {
        debugPrint('ImageUtils: Resizing image from ${image.width}x${image.height} to max $maxImageDimension');
        
        // Calculate new dimensions maintaining aspect ratio
        double aspectRatio = image.width / image.height;
        int newWidth, newHeight;
        
        if (image.width > image.height) {
          newWidth = maxImageDimension;
          newHeight = (maxImageDimension / aspectRatio).round();
        } else {
          newHeight = maxImageDimension;
          newWidth = (maxImageDimension * aspectRatio).round();
        }
        
        // Resize image
        processedImage = img.copyResize(
          image,
          width: newWidth,
          height: newHeight,
          interpolation: img.Interpolation.linear,
        );
        
        debugPrint('ImageUtils: Resized to ${newWidth}x${newHeight}');
      }
      
      // Convert to JPEG format for better compression
      final jpegBytes = img.encodeJpg(processedImage, quality: quality);
      final compressedSize = jpegBytes.length;
      
      debugPrint('ImageUtils: Compressed size: ${getFileSizeString(compressedSize)}');
      debugPrint('ImageUtils: Compression ratio: ${(originalSize / compressedSize).toStringAsFixed(2)}x');
      
      // Validate final size
      if (!isValidFileSize(compressedSize)) {
        throw Exception('Image still too large after compression. Please try a smaller image.');
      }
      
      return Uint8List.fromList(jpegBytes);
    } catch (e) {
      debugPrint('ImageUtils: Error compressing image: $e');
      rethrow;
    }
  }
  
  /// Validate image before upload
  static Future<Map<String, dynamic>> validateImageForUpload(XFile imageFile) async {
    try {
      debugPrint('ImageUtils: Starting validation for file: ${imageFile.path}');
      
      // Check file size first
      final fileSize = await imageFile.length();
      debugPrint('ImageUtils: File size: ${getFileSizeString(fileSize)}');
      
      if (!isValidFileSize(fileSize)) {
        return {
          'valid': false,
          'error': 'File size too large. Maximum allowed: ${getFileSizeString(maxFileSizeBytes)}',
          'currentSize': getFileSizeString(fileSize),
        };
      }
      
      // Try to decode image to check if it's a valid image format
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) {
        return {
          'valid': false,
          'error': 'Invalid image format or corrupted file. Please use JPEG, PNG, GIF, or WebP format.',
        };
      }
      
      debugPrint('ImageUtils: Image decoded successfully. Dimensions: ${image.width}x${image.height}');
      
      // Check image dimensions
      if (!isValidImageDimensions(image.width, image.height)) {
        return {
          'valid': false,
          'error': 'Image dimensions too large. Maximum allowed: ${maxImageDimension}x${maxImageDimension}',
          'currentDimensions': '${image.width}x${image.height}',
        };
      }
      
      // Check file extension (but be more lenient since we already validated the image content)
      final extension = imageFile.path.split('.').last.toLowerCase();
      final allowedExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp'];
      
      debugPrint('ImageUtils: File extension: $extension');
      
      // If extension is not in allowed list, but image decoded successfully, 
      // we'll still allow it but warn the user
      if (!allowedExtensions.contains(extension)) {
        debugPrint('ImageUtils: Warning - file extension $extension not in allowed list, but image is valid');
      }
      
      return {
        'valid': true,
        'fileSize': getFileSizeString(fileSize),
        'dimensions': '${image.width}x${image.height}',
        'extension': extension,
        'format': _getImageFormat(image),
      };
    } catch (e) {
      debugPrint('ImageUtils: Validation error: $e');
      return {
        'valid': false,
        'error': 'Error validating image: $e',
      };
    }
  }
  
  /// Get image format from decoded image
  static String _getImageFormat(img.Image image) {
    // This is a simple heuristic - in practice, the format is determined by how we encode it
    return 'JPEG'; // We always convert to JPEG for upload
  }
  
  /// Create image preview for UI
  static Future<Uint8List?> createImagePreview(XFile imageFile, {int maxDimension = 200}) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return null;
      
      // Resize for preview
      final previewImage = img.copyResize(
        image,
        width: image.width > image.height ? maxDimension : null,
        height: image.height > image.width ? maxDimension : null,
        interpolation: img.Interpolation.linear,
      );
      
      return Uint8List.fromList(img.encodeJpg(previewImage, quality: 80));
    } catch (e) {
      debugPrint('Error creating image preview: $e');
      return null;
    }
  }
  
  /// Get image info for display
  static Future<Map<String, dynamic>> getImageInfo(XFile imageFile) async {
    try {
      debugPrint('ImageUtils: Getting image info for file: ${imageFile.path}');
      
      final fileSize = await imageFile.length();
      final dimensions = await getImageDimensions(imageFile);
      final extension = imageFile.path.split('.').last.toLowerCase();
      
      final isValidSize = isValidFileSize(fileSize);
      final isValidDimensions = dimensions['width']! > 0 && dimensions['height']! > 0 && 
                                isValidImageDimensions(dimensions['width']!, dimensions['height']!);
      
      debugPrint('ImageUtils: File size: ${getFileSizeString(fileSize)}, Valid: $isValidSize');
      debugPrint('ImageUtils: Dimensions: ${dimensions['width']}x${dimensions['height']}, Valid: $isValidDimensions');
      debugPrint('ImageUtils: Extension: $extension');
      
      return {
        'fileSize': getFileSizeString(fileSize),
        'dimensions': '${dimensions['width']}x${dimensions['height']}',
        'extension': extension.toUpperCase(),
        'isValidSize': isValidSize,
        'isValidDimensions': isValidDimensions,
        'isValidFormat': dimensions['width']! > 0 && dimensions['height']! > 0,
      };
    } catch (e) {
      debugPrint('ImageUtils: Error getting image info: $e');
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
