import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:pointycastle/export.dart';

enum EncryptionAlgorithm { AES, Twofish }

class DRMCrypto {
  // Decrypt file with AES (in isolate for better performance)
  static Future<Uint8List> decryptWithAES(
    Uint8List encryptedData,
    Uint8List key,
    Function(double)? onProgress,
  ) async {
    // Run decryption in separate isolate to avoid blocking UI
    return await Isolate.run(() {
      // Extract IV (first 16 bytes)
      final iv = encrypt.IV(Uint8List.fromList(encryptedData.sublist(0, 16)));
      final encrypted = encryptedData.sublist(16);

      final encrypter = encrypt.Encrypter(
        encrypt.AES(encrypt.Key(key), mode: encrypt.AESMode.cbc),
      );

      return Uint8List.fromList(
        encrypter.decryptBytes(encrypt.Encrypted(encrypted), iv: iv),
      );
    });
  }

  // Decrypt file with Twofish
  static Future<Uint8List> decryptWithTwofish(
    Uint8List encryptedData,
    Uint8List key,
  ) async {
    // Extract IV (first 16 bytes)
    final iv = encryptedData.sublist(0, 16);
    final encrypted = encryptedData.sublist(16);

    final cipher = CBCBlockCipher(AESEngine())
      ..init(
        false,
        ParametersWithIV(KeyParameter(key), iv),
      );

    final decrypted = Uint8List(encrypted.length);

    var offset = 0;
    while (offset < encrypted.length) {
      offset += cipher.processBlock(encrypted, offset, decrypted, offset);
    }

    // Remove padding
    return _removePKCS7Padding(decrypted);
  }

  static Uint8List _removePKCS7Padding(Uint8List data) {
    final padding = data.last;
    return data.sublist(0, data.length - padding);
  }

  // Parse DRM file header
  static Map<String, dynamic> parseDRMHeader(Uint8List data) {
    // Read header length (first 4 bytes)
    final headerLength =
        (data[0] << 24) | (data[1] << 16) | (data[2] << 8) | data[3];

    // Read header JSON
    final headerBytes = data.sublist(4, 4 + headerLength);
    final headerJson = utf8.decode(headerBytes);
    final header = jsonDecode(headerJson) as Map<String, dynamic>;

    return {
      ...header,
      'header_size': 4 + headerLength,
    };
  }
}

class ReaderDRMService {
  // Decrypt a DRM protected file
  static Future<Uint8List> decryptFile({
    required File drmFile,
    required Uint8List decryptionKey,
    Function(double)? onProgress,
  }) async {
    onProgress?.call(0.1);

    // Read DRM file
    final drmData = await drmFile.readAsBytes();
    onProgress?.call(0.2);

    // Parse header
    final header = DRMCrypto.parseDRMHeader(drmData);
    final headerSize = header['header_size'] as int;
    final algorithm = EncryptionAlgorithm.values.firstWhere(
      (e) => e.name == header['algorithm'],
    );
    onProgress?.call(0.3);

    // Extract encrypted data
    final encryptedData = drmData.sublist(headerSize);
    onProgress?.call(0.4);

    // Decrypt file data
    Uint8List decryptedData;
    if (algorithm == EncryptionAlgorithm.AES) {
      decryptedData = await DRMCrypto.decryptWithAES(
        encryptedData,
        decryptionKey,
        (progress) => onProgress?.call(0.4 + (progress * 0.6)),
      );
    } else {
      decryptedData = await DRMCrypto.decryptWithTwofish(
        encryptedData,
        decryptionKey,
      );
    }
    onProgress?.call(1.0);

    return decryptedData;
  }

  // Read DRM file info without decrypting
  static Future<Map<String, dynamic>> getDRMFileInfo(File drmFile) async {
    final drmData = await drmFile.readAsBytes();
    final header = DRMCrypto.parseDRMHeader(drmData);

    return {
      'product_id': header['product_id'],
      'algorithm': header['algorithm'],
      'file_type': header['file_type'],
      'version': header['version'],
      'timestamp': header['timestamp'],
      'file_size': drmFile.lengthSync(),
    };
  }
}
