import 'dart:convert';
import 'package:http/http.dart' as http;

class DRMApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';

  /// Store encrypted product to backend server
  static Future<Map<String, dynamic>> storeEncryptedProduct({
    required String productType,
    required String title,
    required String version,
    required String description,
    required String encryptedKey,
    required String algorithm,
    required String originalFilename,
    required String encryptedFilename,
    required int fileSize,
    required String fileHash,
  }) async {
    try {
      print('📤 Uploading encrypted product to server...');
      print('   Endpoint: $baseUrl/drm/store-product');

      final response = await http.post(
        Uri.parse('$baseUrl/drm/store-product'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'product_type': productType,
          'title': title,
          'version': version,
          'description': description,
          'encrypted_key': encryptedKey,
          'algorithm': algorithm,
          'original_filename': originalFilename,
          'encrypted_filename': encryptedFilename,
          'file_size': fileSize,
          'file_hash': fileHash,
        }),
      );

      print('   Status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        print('✅ Product stored successfully');
        print('   Product ID: ${data['product']['id']}');
        print('   Title: ${data['product']['title']}');
        return {
          'success': true,
          'product_id': data['product']['id'],
          'message': data['message'],
          'data': data['product'],
        };
      } else {
        print('❌ Failed to store product: ${response.body}');
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Failed to store product',
        };
      }
    } catch (e) {
      print('❌ Error uploading product: $e');
      return {
        'success': false,
        'message': 'Network error: $e',
      };
    }
  }
}
